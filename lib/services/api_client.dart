import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';

/// Error dari API (status 4xx / 5xx) atau gagal terhubung.
class ApiException implements Exception {
  // Pesan error yang akan ditampilkan ke pengguna
  final String message;
  // Kode status HTTP dari server (bisa kosong kalau gagal koneksi)
  final int? statusCode;

  /// Pesan kesalahan per field untuk status 422, contoh: {'email': 'Email sudah dipakai'}
  final Map<String, String> fieldErrors;

  // Konstruktor untuk membuat objek error API
  ApiException(this.message, {this.statusCode, this.fieldErrors = const {}});

  /// Membaca isi "errors" dari respons gagal.
  /// Mendukung bentuk [{field, message}] maupun {field: pesan}.
  static Map<String, String> bacaErrors(dynamic errors) {
    // Siapkan map kosong untuk menampung pasangan nama field dan pesan error-nya
    final hasil = <String, String>{};
    // Jika server mengirim daftar error berbentuk List
    if (errors is List) {
      for (final e in errors) {
        if (e is Map) {
          // Ambil nama field (dari 'field' atau 'param') dan pesan error-nya
          hasil[(e['field'] ?? e['param'] ?? '').toString()] =
              (e['message'] ?? e['msg'] ?? '').toString();
        }
      }
    // Jika server mengirim error langsung dalam bentuk Map {field: pesan}
    } else if (errors is Map) {
      errors.forEach((k, v) => hasil[k.toString()] = v.toString());
    }
    return hasil;
  }

  // Tampilkan pesan error saat objek ini diubah menjadi teks
  @override
  String toString() => message;
}

/// Respons API: { success, message, data }.
class ApiResponse {
  // Penanda apakah permintaan berhasil atau gagal
  final bool success;
  // Pesan dari server
  final String message;
  // Isi data utama dari respons server
  final dynamic data;
  final Map<String, dynamic> raw; // seluruh isi JSON (mis. untuk "pagination")

  // Konstruktor untuk membuat objek ApiResponse
  const ApiResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.raw,
  });

  // Mengubah JSON mentah dari server menjadi objek ApiResponse
  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: json['data'],
      raw: json,
    );
  }
}

/// Kontrak pemanggil API. Ada dua isi:
/// - HttpApiClient : memanggil Back-End sungguhan
/// - MockApiClient : data contoh di dalam aplikasi
/// Service dan ViewModel tidak perlu tahu yang mana yang dipakai.
abstract class ApiClient {
  /// Token login. Diisi AuthViewModel setelah login / pulihkan sesi.
  String? token;

  // Mengambil data dari server (GET)
  Future<ApiResponse> get(String path, {Map<String, String>? query});
  // Mengirim data baru ke server (POST)
  Future<ApiResponse> post(String path, {Map<String, dynamic>? body});
  // Memperbarui seluruh data di server (PUT)
  Future<ApiResponse> put(String path, {Map<String, dynamic>? body});
  // Memperbarui sebagian data di server (PATCH)
  Future<ApiResponse> patch(String path, {Map<String, dynamic>? body});
  // Menghapus data di server (DELETE)
  Future<ApiResponse> delete(String path);
  // Mengecek apakah server aktif dan siap menerima permintaan
  Future<bool> cekKesehatan();
}

/// Memanggil REST API Back-End lewat paket http.
class HttpApiClient extends ApiClient {
  // Objek client HTTP untuk mengirim request ke server
  final http.Client _client = http.Client();

  // Menggabungkan base URL, path endpoint, dan query parameter menjadi alamat URL lengkap
  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    return (query == null || query.isEmpty)
        ? uri
        : uri.replace(queryParameters: query);
  }

  // Menyiapkan header HTTP (format JSON dan token login jika ada)
  Map<String, String> get _header {
    final t = token;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // Sertakan header Authorization hanya jika token sudah terisi
      if (t != null) 'Authorization': ApiConfig.headerAuth(t),
    };
  }

  // Mengirim permintaan GET ke endpoint tujuan
  @override
  Future<ApiResponse> get(String path, {Map<String, String>? query}) =>
      _kirim(() => _client.get(_uri(path, query), headers: _header));

  // Mengirim permintaan POST beserta data body dalam format JSON
  @override
  Future<ApiResponse> post(String path, {Map<String, dynamic>? body}) => _kirim(
      () => _client.post(_uri(path, null),
          headers: _header, body: jsonEncode(body ?? {})));

  // Mengirim permintaan PUT beserta data body dalam format JSON
  @override
  Future<ApiResponse> put(String path, {Map<String, dynamic>? body}) => _kirim(
      () => _client.put(_uri(path, null),
          headers: _header, body: jsonEncode(body ?? {})));

  // Mengirim permintaan PATCH beserta data body dalam format JSON
  @override
  Future<ApiResponse> patch(String path, {Map<String, dynamic>? body}) =>
      _kirim(() => _client.patch(_uri(path, null),
          headers: _header, body: jsonEncode(body ?? {})));

  // Mengirim permintaan DELETE ke endpoint tujuan
  @override
  Future<ApiResponse> delete(String path) =>
      _kirim(() => _client.delete(_uri(path, null), headers: _header));

  // Mengecek kesehatan server lewat endpoint health check
  @override
  Future<bool> cekKesehatan() async {
    try {
      // Kirim GET ke healthUrl dengan batas waktu tunggu
      final res = await _client
          .get(Uri.parse(ApiConfig.healthUrl), headers: const {'Accept': 'application/json'})
          .timeout(ApiConfig.batasWaktu);
      // Jika status bukan 200 OK, anggap server bermasalah
      if (res.statusCode != 200) return false;
      // Ubah isi respons menjadi JSON
      final json = jsonDecode(utf8.decode(res.bodyBytes));
      if (json is! Map<String, dynamic>) return false;
      final data = json['data'];
      // Server sehat jika success == true dan data.status == 'ok'
      return json['success'] == true && data is Map && data['status'] == 'ok';
    } catch (_) {
      // Jika terjadi error jaringan atau parsing, kembalikan false
      return false;
    }
  }

  // Menjalankan request HTTP dengan timeout dan penanganan error jaringan
  Future<ApiResponse> _kirim(Future<http.Response> Function() request) async {
    try {
      // Tunggu respons server maksimal sesuai batas waktu
      final res = await request().timeout(ApiConfig.batasWaktu);
      // Proses respons mentah menjadi ApiResponse
      return _baca(res);
    } on ApiException {
      // Teruskan ApiException apa adanya jika sudah dibentuk di _baca
      rethrow;
    } on TimeoutException {
      // Jika waktu tunggu habis, lempar pesan timeout yang ramah
      throw ApiException('Server terlalu lama merespons. Coba lagi.');
    } catch (_) {
      // Jika gagal terhubung ke server, lempar pesan error koneksi
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet atau alamat API.');
    }
  }

  // Membaca respons HTTP, memvalidasi status sukses, lalu mengubahnya menjadi ApiResponse
  ApiResponse _baca(http.Response res) {
    Map<String, dynamic> json;
    try {
      // Decode byte respons UTF-8 menjadi objek JSON
      final hasil = jsonDecode(utf8.decode(res.bodyBytes));
      json = hasil is Map<String, dynamic> ? hasil : <String, dynamic>{};
    } on FormatException {
      // Jika isi balasan bukan JSON yang valid, lempar ApiException
      throw ApiException('Respons server tidak valid.',
          statusCode: res.statusCode);
    }

    // Anggap berhasil jika status HTTP di bawah 400 dan field success bukan false
    final berhasil = res.statusCode < 400 && json['success'] != false;
    if (!berhasil) {
      // Jika gagal, lempar ApiException lengkap dengan pesan, statusCode, dan fieldErrors
      throw ApiException(
        (json['message'] ?? 'Terjadi kesalahan (${res.statusCode}).')
            .toString(),
        statusCode: res.statusCode,
        fieldErrors: ApiException.bacaErrors(json['errors']),
      );
    }
    // Kembalikan respons yang sudah rapi dalam bentuk ApiResponse
    return ApiResponse.fromJson(json);
  }
}

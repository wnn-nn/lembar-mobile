import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';

/// Error dari API (status 4xx / 5xx) atau gagal terhubung.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// Pesan kesalahan per field untuk status 422, contoh: {'email': 'Email sudah dipakai'}
  final Map<String, String> fieldErrors;

  ApiException(this.message, {this.statusCode, this.fieldErrors = const {}});

  /// Membaca isi "errors" dari respons gagal.
  /// Mendukung bentuk [{field, message}] maupun {field: pesan}.
  static Map<String, String> bacaErrors(dynamic errors) {
    final hasil = <String, String>{};
    if (errors is List) {
      for (final e in errors) {
        if (e is Map) {
          hasil[(e['field'] ?? e['param'] ?? '').toString()] =
              (e['message'] ?? e['msg'] ?? '').toString();
        }
      }
    } else if (errors is Map) {
      errors.forEach((k, v) => hasil[k.toString()] = v.toString());
    }
    return hasil;
  }

  @override
  String toString() => message;
}

/// Respons API: { success, message, data }.
class ApiResponse {
  final bool success;
  final String message;
  final dynamic data;
  final Map<String, dynamic> raw; // seluruh isi JSON (mis. untuk "pagination")

  const ApiResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.raw,
  });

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

  Future<ApiResponse> get(String path, {Map<String, String>? query});
  Future<ApiResponse> post(String path, {Map<String, dynamic>? body});
  Future<ApiResponse> put(String path, {Map<String, dynamic>? body});
  Future<ApiResponse> patch(String path, {Map<String, dynamic>? body});
  Future<ApiResponse> delete(String path);
  Future<bool> cekKesehatan();
}

/// Memanggil REST API Back-End lewat paket http.
class HttpApiClient extends ApiClient {
  final http.Client _client = http.Client();

  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    return (query == null || query.isEmpty)
        ? uri
        : uri.replace(queryParameters: query);
  }

  Map<String, String> get _header {
    final t = token;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (t != null) 'Authorization': ApiConfig.headerAuth(t),
    };
  }

  @override
  Future<ApiResponse> get(String path, {Map<String, String>? query}) =>
      _kirim(() => _client.get(_uri(path, query), headers: _header));

  @override
  Future<ApiResponse> post(String path, {Map<String, dynamic>? body}) => _kirim(
      () => _client.post(_uri(path, null),
          headers: _header, body: jsonEncode(body ?? {})));

  @override
  Future<ApiResponse> put(String path, {Map<String, dynamic>? body}) => _kirim(
      () => _client.put(_uri(path, null),
          headers: _header, body: jsonEncode(body ?? {})));

  @override
  Future<ApiResponse> patch(String path, {Map<String, dynamic>? body}) =>
      _kirim(() => _client.patch(_uri(path, null),
          headers: _header, body: jsonEncode(body ?? {})));

  @override
  Future<ApiResponse> delete(String path) =>
      _kirim(() => _client.delete(_uri(path, null), headers: _header));

  @override
  Future<bool> cekKesehatan() async {
    try {
      final res = await _client
          .get(Uri.parse(ApiConfig.healthUrl), headers: const {'Accept': 'application/json'})
          .timeout(ApiConfig.batasWaktu);
      if (res.statusCode != 200) return false;
      final json = jsonDecode(utf8.decode(res.bodyBytes));
      if (json is! Map<String, dynamic>) return false;
      final data = json['data'];
      return json['success'] == true && data is Map && data['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  Future<ApiResponse> _kirim(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(ApiConfig.batasWaktu);
      return _baca(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Server terlalu lama merespons. Coba lagi.');
    } catch (_) {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet atau alamat API.');
    }
  }

  ApiResponse _baca(http.Response res) {
    Map<String, dynamic> json;
    try {
      final hasil = jsonDecode(utf8.decode(res.bodyBytes));
      json = hasil is Map<String, dynamic> ? hasil : <String, dynamic>{};
    } on FormatException {
      throw ApiException('Respons server tidak valid.',
          statusCode: res.statusCode);
    }

    final berhasil = res.statusCode < 400 && json['success'] != false;
    if (!berhasil) {
      throw ApiException(
        (json['message'] ?? 'Terjadi kesalahan (${res.statusCode}).')
            .toString(),
        statusCode: res.statusCode,
        fieldErrors: ApiException.bacaErrors(json['errors']),
      );
    }
    return ApiResponse.fromJson(json);
  }
}

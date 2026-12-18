import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';

/// Mengatur login, register, logout, dan profil pengguna.
class AuthViewModel extends ChangeNotifier {
  // Dependensi untuk client API, layanan autentikasi, dan penyimpanan sesi lokal
  final ApiClient _api;
  final AuthService _service;
  final SessionService _session;

  AuthViewModel(this._api, this._service, this._session);

  // Data pengguna yang sedang login (null jika belum login / tamu)
  UserModel? user;
  bool sudahSiap = false; // true setelah sesi tersimpan selesai dibaca
  // Penanda proses loading saat request login/register/ubah profil berjalan
  bool isLoading = false;
  String? judulError; // judul tebal pada kotak error (opsional)
  // Pesan error yang ditampilkan ke antarmuka jika proses gagal
  String? pesanError;

  /// true = pengguna memilih "Jelajahi sebagai Tamu" (hanya lihat & cari buku).
  bool modeTamu = false;

  // Mengecek apakah pengguna saat ini sudah login
  bool get sudahLogin => user != null;

  // Mengaktifkan mode tamu agar pengguna bisa langsung menjelajahi katalog buku
  void masukSebagaiTamu() {
    modeTamu = true;
    notifyListeners();
  }

  /// Dipanggil saat aplikasi dibuka: baca token yang tersimpan.
  Future<void> pulihkanSesi() async {
    // Ambil token dan data user dari penyimpanan HP
    final token = await _session.ambilToken();
    final tersimpan = await _session.ambilUser();
    // Jika keduanya tersedia, pasang kembali token ke ApiClient dan isi user
    if (token != null && tersimpan != null) {
      _api.token = token;
      user = tersimpan;
    }
    // Tandai sesi sudah selesai diperiksa lalu beri tahu UI
    sudahSiap = true;
    notifyListeners();
  }

  /// Mengembalikan true kalau login berhasil.
  Future<bool> login(String email, String password) async {
    // Mulai loading dan bersihkan pesan error sebelumnya
    isLoading = true;
    pesanError = null;
    judulError = null;
    notifyListeners();
    try {
      // Kirim permintaan login ke AuthService
      final hasil = await _service.login(email.trim(), password);

      // Akun Admin khusus Web: ditolak di aplikasi Mobile.
      if (hasil.user.role == 'admin') {
        _api.token = null;
        judulError = 'Akses Admin Khusus Web';
        pesanError =
            'Akun ${email.trim()} tidak dapat masuk lewat aplikasi Mobile. Silakan login di Web Desktop.';
        return false;
      }

      // Simpan token ke ApiClient, simpan data user ke state dan ke memori HP
      _api.token = hasil.token;
      user = hasil.user;
      await _session.simpan(hasil.token, hasil.user);
      return true;
    } catch (e) {
      // Jika status 401, tampilkan pesan kredensial salah yang lebih jelas
      if (e is ApiException && e.statusCode == 401) {
        judulError = 'Email atau kata sandi salah';
        pesanError =
            'Periksa kembali email dan kata sandi akun Pengguna yang Anda daftarkan.';
      } else {
        // Selain 401, ambil pesan error umum
        pesanError = ambilPesanError(e);
      }
      return false;
    } finally {
      // Matikan loading dan perbarui tampilan UI
      isLoading = false;
      notifyListeners();
    }
  }

  /// Daftar akun baru lalu langsung login.
  Future<bool> register(String name, String email, String password) async {
    // Mulai loading dan bersihkan pesan error sebelumnya
    isLoading = true;
    pesanError = null;
    judulError = null;
    notifyListeners();
    try {
      // Kirim data pendaftaran ke server
      await _service.register(name.trim(), email.trim(), password);
    } catch (e) {
      // Jika email sudah terdaftar (409), beri penjelasan khusus
      if (e is ApiException && e.statusCode == 409) {
        judulError = 'Email sudah terdaftar';
        pesanError =
            'Email ${email.trim()} sudah memiliki akun. Silakan masuk dengan kata sandi akun tersebut atau gunakan email lain.';
      } else {
        pesanError = ambilPesanError(e);
      }
      isLoading = false;
      notifyListeners();
      return false;
    }
    // login otomatis setelah register berhasil
    isLoading = false;
    return login(email, password);
  }

  // Mengeluarkan pengguna dari akun dan menghapus sesi tersimpan
  Future<void> logout() async {
    try {
      // Beri tahu server bahwa user logout
      await _service.logout();
    } catch (_) {
      // tidak masalah kalau gagal: token tetap dihapus di perangkat
    }
    // Kosongkan token, data user, dan hapus data di SharedPreferences
    _api.token = null;
    user = null;
    modeTamu = true; // setelah logout kembali ke Mode Tamu
    await _session.hapus();
    notifyListeners();
  }

  // Memperbarui nama profil pengguna
  Future<bool> ubahProfil(String nama) async {
    isLoading = true;
    pesanError = null;
    judulError = null;
    notifyListeners();
    try {
      // Kirim nama baru bersama email user saat ini ke server
      final baru = await _service.ubahProfil(nama.trim(), user?.email ?? '');
      // jaga data lama kalau Back-End hanya mengirim sebagian
      user = UserModel(
        id: baru.id != 0 ? baru.id : (user?.id ?? 0),
        name: baru.name.isNotEmpty ? baru.name : nama.trim(),
        email: baru.email.isNotEmpty ? baru.email : (user?.email ?? ''),
        role: baru.role,
      );
      // Perbarui data user yang tersimpan di perangkat
      final token = _api.token;
      if (token != null) await _session.simpan(token, user!);
      return true;
    } catch (e) {
      pesanError = ambilPesanError(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Menghapus pesan error yang sedang tampil di layar
  void hapusError() {
    if (pesanError != null || judulError != null) {
      pesanError = null;
      judulError = null;
      notifyListeners();
    }
  }
}

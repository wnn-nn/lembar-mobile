import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';

/// Mengatur login, register, logout, dan profil pengguna.
class AuthViewModel extends ChangeNotifier {
  final ApiClient _api;
  final AuthService _service;
  final SessionService _session;

  AuthViewModel(this._api, this._service, this._session);

  UserModel? user;
  bool sudahSiap = false; // true setelah sesi tersimpan selesai dibaca
  bool isLoading = false;
  String? judulError; // judul tebal pada kotak error (opsional)
  String? pesanError;

  /// true = pengguna memilih "Jelajahi sebagai Tamu" (hanya lihat & cari buku).
  bool modeTamu = false;

  bool get sudahLogin => user != null;

  void masukSebagaiTamu() {
    modeTamu = true;
    notifyListeners();
  }

  /// Dipanggil saat aplikasi dibuka: baca token yang tersimpan.
  Future<void> pulihkanSesi() async {
    final token = await _session.ambilToken();
    final tersimpan = await _session.ambilUser();
    if (token != null && tersimpan != null) {
      _api.token = token;
      user = tersimpan;
    }
    sudahSiap = true;
    notifyListeners();
  }

  /// Mengembalikan true kalau login berhasil.
  Future<bool> login(String email, String password) async {
    isLoading = true;
    pesanError = null;
    judulError = null;
    notifyListeners();
    try {
      final hasil = await _service.login(email.trim(), password);

      // Akun Admin khusus Web: ditolak di aplikasi Mobile.
      if (hasil.user.role == 'admin') {
        _api.token = null;
        judulError = 'Akses Admin Khusus Web';
        pesanError =
            'Akun ${email.trim()} tidak dapat masuk lewat aplikasi Mobile. Silakan login di Web Desktop.';
        return false;
      }

      _api.token = hasil.token;
      user = hasil.user;
      await _session.simpan(hasil.token, hasil.user);
      return true;
    } catch (e) {
      if (e is ApiException && e.statusCode == 401) {
        judulError = 'Email atau kata sandi salah';
        pesanError =
            'Periksa kembali email dan kata sandi akun Pengguna yang Anda daftarkan.';
      } else {
        pesanError = ambilPesanError(e);
      }
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Daftar akun baru lalu langsung login.
  Future<bool> register(String name, String email, String password) async {
    isLoading = true;
    pesanError = null;
    judulError = null;
    notifyListeners();
    try {
      await _service.register(name.trim(), email.trim(), password);
    } catch (e) {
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

  Future<void> logout() async {
    try {
      await _service.logout();
    } catch (_) {
      // tidak masalah kalau gagal: token tetap dihapus di perangkat
    }
    _api.token = null;
    user = null;
    modeTamu = true; // setelah logout kembali ke Mode Tamu
    await _session.hapus();
    notifyListeners();
  }

  Future<bool> ubahProfil(String nama) async {
    isLoading = true;
    pesanError = null;
    judulError = null;
    notifyListeners();
    try {
      final baru = await _service.ubahProfil(nama.trim(), user?.email ?? '');
      // jaga data lama kalau Back-End hanya mengirim sebagian
      user = UserModel(
        id: baru.id != 0 ? baru.id : (user?.id ?? 0),
        name: baru.name.isNotEmpty ? baru.name : nama.trim(),
        email: baru.email.isNotEmpty ? baru.email : (user?.email ?? ''),
        role: baru.role,
      );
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

  void hapusError() {
    if (pesanError != null || judulError != null) {
      pesanError = null;
      judulError = null;
      notifyListeners();
    }
  }
}

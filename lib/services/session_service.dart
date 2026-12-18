import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

/// Menyimpan sesi login di perangkat (SharedPreferences),
/// supaya pengguna tidak perlu login ulang setiap membuka aplikasi.
class SessionService {
  // Nama kunci penyimpanan di SharedPreferences untuk token dan data user
  static const String _kunciToken = 'token';
  static const String _kunciUser = 'user';

  // Menyimpan token login dan profil user ke penyimpanan lokal HP
  Future<void> simpan(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunciToken, token);
    await prefs.setString(_kunciUser, jsonEncode(user.toJson()));
  }

  // Mengambil token login yang tersimpan (mengembalikan null jika belum ada)
  Future<String?> ambilToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kunciToken);
  }

  // Mengambil data profil user yang tersimpan dari JSON di perangkat
  Future<UserModel?> ambilUser() async {
    final prefs = await SharedPreferences.getInstance();
    final teks = prefs.getString(_kunciUser);
    // Jika belum pernah tersimpan, kembalikan null
    if (teks == null) return null;
    try {
      // Ubah teks JSON kembali menjadi objek UserModel
      return UserModel.fromJson(jsonDecode(teks) as Map<String, dynamic>);
    } catch (_) {
      // Jika data JSON rusak, kembalikan null agar pengguna login ulang
      return null;
    }
  }

  // Menghapus token dan data user dari penyimpanan HP saat logout
  Future<void> hapus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunciToken);
    await prefs.remove(_kunciUser);
  }
}

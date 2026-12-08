import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

/// Menyimpan sesi login di perangkat (SharedPreferences),
/// supaya pengguna tidak perlu login ulang setiap membuka aplikasi.
class SessionService {
  static const String _kunciToken = 'token';
  static const String _kunciUser = 'user';

  Future<void> simpan(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunciToken, token);
    await prefs.setString(_kunciUser, jsonEncode(user.toJson()));
  }

  Future<String?> ambilToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kunciToken);
  }

  Future<UserModel?> ambilUser() async {
    final prefs = await SharedPreferences.getInstance();
    final teks = prefs.getString(_kunciUser);
    if (teks == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(teks) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> hapus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunciToken);
    await prefs.remove(_kunciUser);
  }
}

import '../core/json_helper.dart';

/// Data pengguna yang sedang login.
class UserModel {
  // ID unik pengguna di database.
  final int id;
  // Nama lengkap pengguna.
  final String name;
  // Alamat email pengguna.
  final String email;
  // Peran akun pengguna (bawaannya 'user').
  final String role;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'user',
  });

  // Mengubah JSON profil pengguna dari API menjadi objek UserModel.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: toInt(json['id']),
      name: toStr(json['name']),
      email: toStr(json['email']),
      role: toStr(json['role'], 'user'),
    );
  }

  // Mengubah objek UserModel menjadi Map JSON (dipakai saat menyimpan sesi ke HP).
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
      };

  /// Huruf pertama nama, dipakai untuk avatar.
  // String get inisial => name.isEmpty ? '?' : name[0].toUpperCase();
  String get inisial {
    // Pisahkan nama berdasarkan spasi dan buang bagian yang kosong.
    final kata = name.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty).toList();
    // Jika nama kosong, tampilkan tanda tanya.
    if (kata.isEmpty) return '?';
    // Jika hanya terdiri dari 1 kata, ambil huruf pertamanya saja.
    if (kata.length == 1) return kata[0][0].toUpperCase();
    // Jika 2 kata atau lebih, ambil huruf pertama dari dua kata pertama.
    return (kata[0][0] + kata[1][0]).toUpperCase();
  }
}

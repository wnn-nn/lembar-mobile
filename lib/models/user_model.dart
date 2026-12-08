import '../core/json_helper.dart';

/// Data pengguna yang sedang login.
class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'user',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: toInt(json['id']),
      name: toStr(json['name']),
      email: toStr(json['email']),
      role: toStr(json['role'], 'user'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
      };

  /// Huruf pertama nama, dipakai untuk avatar.
  String get inisial => name.isEmpty ? '?' : name[0].toUpperCase();
}

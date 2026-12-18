import '../core/json_helper.dart';

/// Satu genre buku (Romance, Fantasy, Mystery, dst).
class GenreModel {
  // ID unik genre dari database.
  final int id;
  // Nama genre yang ditampilkan di filter atau badge buku.
  final String name;

  const GenreModel({required this.id, required this.name});

  // Mengubah JSON genre dari API menjadi objek GenreModel.
  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(id: toInt(json['id']), name: toStr(json['name']));
  }
}

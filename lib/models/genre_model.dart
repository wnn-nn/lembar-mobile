import '../core/json_helper.dart';

/// Satu genre buku (Romance, Fantasy, Mystery, dst).
class GenreModel {
  final int id;
  final String name;

  const GenreModel({required this.id, required this.name});

  factory GenreModel.fromJson(Map<String, dynamic> json) {
    return GenreModel(id: toInt(json['id']), name: toStr(json['name']));
  }
}

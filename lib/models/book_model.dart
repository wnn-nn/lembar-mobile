import '../core/json_helper.dart';

/// Data satu buku (tabel books).
class BookModel {
  final int id;
  final String title;
  final String author;
  final String synopsis;
  final int price;
  final int stock;
  final String? coverUrl;
  final int? genreId;
  final String genre;
  final String category; // Novel / Komik (boleh kosong)

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    this.synopsis = '',
    this.price = 0,
    this.stock = 0,
    this.coverUrl,
    this.genreId,
    this.genre = '',
    this.category = '',
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    // genre bisa berupa teks ("Romance") atau objek ({id, name})
    final genreJson = json['genre'];
    int? genreId = toIntOrNull(json['genre_id']);
    String namaGenre = '';
    if (genreJson is Map) {
      namaGenre = toStr(genreJson['name']);
      genreId ??= toIntOrNull(genreJson['id']);
    } else if (genreJson != null) {
      namaGenre = genreJson.toString();
    } else {
      namaGenre = toStr(json['genre_name']);
    }

    final cover = toStr(json['cover_url']);

    return BookModel(
      id: toInt(json['id']),
      title: toStr(json['title']),
      author: toStr(json['author']),
      synopsis: toStr(json['synopsis']),
      price: toInt(json['price']),
      stock: toInt(json['stock']),
      coverUrl: cover.isEmpty ? null : cover,
      genreId: genreId,
      genre: namaGenre,
      category: toStr(json['category']),
    );
  }

  BookModel copyWith({int? id}) {
    return BookModel(
      id: id ?? this.id,
      title: title,
      author: author,
      synopsis: synopsis,
      price: price,
      stock: stock,
      coverUrl: coverUrl,
      genreId: genreId,
      genre: genre,
      category: category,
    );
  }

  bool get habis => stock <= 0;
}

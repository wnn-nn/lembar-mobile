import '../core/json_helper.dart';

/// Data satu buku (tabel books).
class BookModel {
  // ID unik buku di database.
  final int id;
  // Judul lengkap buku.
  final String title;
  // Nama penulis buku.
  final String author;
  // Ringkasan cerita atau deskripsi buku.
  final String synopsis;
  // Harga buku dalam satuan Rupiah.
  final int price;
  // Jumlah stok buku yang masih tersedia.
  final int stock;
  // Alamat URL gambar sampul buku (bisa null jika tidak ada).
  final String? coverUrl;
  // ID genre buku (opsional).
  final int? genreId;
  // Nama genre buku (misalnya Romance, Fantasy).
  final String genre;
  // Kategori umum buku (misalnya Novel atau Komik).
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

  // Mengubah data JSON dari API menjadi objek BookModel.
  factory BookModel.fromJson(Map<String, dynamic> json) {
    // genre bisa berupa teks ("Romance") atau objek ({id, name})
    final genreJson = json['genre'];
    int? genreId = toIntOrNull(json['genre_id']);
    String namaGenre = '';
    // Jika field 'genre' berbentuk objek Map, ambil 'name' dan 'id'-nya.
    if (genreJson is Map) {
      namaGenre = toStr(genreJson['name']);
      genreId ??= toIntOrNull(genreJson['id']);
    } else if (genreJson != null) {
      // Jika berbentuk teks langsung, ubah ke String.
      namaGenre = genreJson.toString();
    } else {
      // Cadangan jika backend mengirim nama genre di field 'genre_name'.
      namaGenre = toStr(json['genre_name']);
    }

    // Ambil URL gambar sampul buku.
    final cover = toStr(json['cover_url']);

    // Susun objek BookModel dengan pembacaan nilai yang aman dari json_helper.
    return BookModel(
      id: toInt(json['id']),
      title: toStr(json['title']),
      author: toStr(json['author']),
      synopsis: toStr(json['synopsis']),
      price: toInt(json['price']),
      stock: toInt(json['stock']),
      // Simpan null jika string URL sampul kosong.
      coverUrl: cover.isEmpty ? null : cover,
      genreId: genreId,
      genre: namaGenre,
      category: toStr(json['category']),
    );
  }

  // Membuat salinan objek BookModel dengan mengganti id-nya (dipakai saat parsing item keranjang).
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

  // Bernilai true jika stok buku sudah nol atau habis.
  bool get habis => stock <= 0;
}

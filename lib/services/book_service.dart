import '../core/json_helper.dart';
import '../models/book_model.dart';
import '../models/genre_model.dart';
import '../models/pagination_model.dart';
import 'api_client.dart';

/// Hasil GET /api/books: daftar buku + info halaman.
class BookListResult {
  // Daftar buku yang dikembalikan untuk halaman ini
  final List<BookModel> books;
  // Informasi halaman (halaman saat ini, total buku, jumlah halaman)
  final PaginationModel pagination;
  const BookListResult(this.books, this.pagination);
}

/// Endpoint buku dan genre.
class BookService {
  // Client API untuk mengambil data buku dan genre
  final ApiClient _api;
  BookService(this._api);

  /// GET /api/books?q=&genre=&sort=&page=&limit=
  Future<BookListResult> ambilBuku({
    String? q,
    int? genreId,
    String sort = 'newest',
    int page = 1,
    int limit = 10,
  }) async {
    // Susun query parameter untuk filter, pencarian, urutan, dan halaman
    final query = <String, String>{
      'sort': sort,
      'page': '$page',
      'limit': '$limit',
      // Tambahkan parameter pencarian hanya jika tidak kosong
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      // Tambahkan parameter genre hanya jika genre dipilih
      if (genreId != null) 'genre': '$genreId',
    };
    // Panggil endpoint daftar buku
    final res = await _api.get('/books', query: query);

    // Daftar buku bisa langsung berupa list, atau ada di dalam data.books
    final data = res.data;
    final List<dynamic> daftar = data is List
        ? data
        : toList(toMap(data)['books'] ?? toMap(data)['items']);

    // pagination bisa di level atas atau di dalam data
    final paginationJson =
        res.raw['pagination'] ?? toMap(data)['pagination'] ?? {};

    // Ubah daftar JSON buku dan info pagination menjadi objek model
    return BookListResult(
      daftar.map((e) => BookModel.fromJson(toMap(e))).toList(),
      PaginationModel.fromJson(toMap(paginationJson)),
    );
  }

  /// GET /api/books/:id
  Future<BookModel> ambilDetail(int id) async {
    // Ambil detail satu buku berdasarkan ID
    final res = await _api.get('/books/$id');
    return BookModel.fromJson(toMap(res.data));
  }

  /// GET /api/genres
  Future<List<GenreModel>> ambilGenre() async {
    // Ambil semua daftar genre yang tersedia lalu ubah ke list GenreModel
    final res = await _api.get('/genres');
    return toList(res.data).map((e) => GenreModel.fromJson(toMap(e))).toList();
  }
}

import '../core/json_helper.dart';
import '../models/book_model.dart';
import '../models/genre_model.dart';
import '../models/pagination_model.dart';
import 'api_client.dart';

/// Hasil GET /api/books: daftar buku + info halaman.
class BookListResult {
  final List<BookModel> books;
  final PaginationModel pagination;
  const BookListResult(this.books, this.pagination);
}

/// Endpoint buku dan genre.
class BookService {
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
    final query = <String, String>{
      'sort': sort,
      'page': '$page',
      'limit': '$limit',
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      if (genreId != null) 'genre': '$genreId',
    };
    final res = await _api.get('/books', query: query);

    // Daftar buku bisa langsung berupa list, atau ada di dalam data.books
    final data = res.data;
    final List<dynamic> daftar = data is List
        ? data
        : toList(toMap(data)['books'] ?? toMap(data)['items']);

    // pagination bisa di level atas atau di dalam data
    final paginationJson =
        res.raw['pagination'] ?? toMap(data)['pagination'] ?? {};

    return BookListResult(
      daftar.map((e) => BookModel.fromJson(toMap(e))).toList(),
      PaginationModel.fromJson(toMap(paginationJson)),
    );
  }

  /// GET /api/books/:id
  Future<BookModel> ambilDetail(int id) async {
    final res = await _api.get('/books/$id');
    return BookModel.fromJson(toMap(res.data));
  }

  /// GET /api/genres
  Future<List<GenreModel>> ambilGenre() async {
    final res = await _api.get('/genres');
    return toList(res.data).map((e) => GenreModel.fromJson(toMap(e))).toList();
  }
}

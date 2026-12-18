import '../core/json_helper.dart';
import '../models/book_model.dart';
import 'api_client.dart';

/// Endpoint favorit: /api/favorites
class FavoriteService {
  // Client API untuk mengakses endpoint buku favorit
  final ApiClient _api;
  FavoriteService(this._api);

  /// GET /api/favorites
  Future<List<BookModel>> ambil() async {
    // Ambil daftar buku favorit milik pengguna dari server
    final res = await _api.get('/favorites');
    return toList(res.data).map((e) {
      final item = toMap(e);
      // bentuk: { id, book_id, book: {...} } atau langsung data buku
      if (item['book'] is Map) return BookModel.fromJson(toMap(item['book']));
      return BookModel.fromJson(item);
    }).toList();
  }

  /// POST /api/favorites  (409 kalau sudah ada)
  Future<void> tambah(int bookId) async {
    // Tandai buku sebagai favorit berdasarkan bookId
    await _api.post('/favorites', body: {'book_id': bookId});
  }

  /// DELETE /api/favorites/:bookId
  Future<void> hapus(int bookId) async {
    // Hapus buku dari daftar favorit pengguna
    await _api.delete('/favorites/$bookId');
  }
}

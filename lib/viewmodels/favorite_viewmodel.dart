import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/book_model.dart';
import '../services/api_client.dart';
import '../services/favorite_service.dart';

/// Mengatur daftar buku favorit milik pengguna.
class FavoriteViewModel extends ChangeNotifier {
  final FavoriteService _service;
  FavoriteViewModel(this._service);

  List<BookModel> daftar = [];
  bool isLoading = false;
  String? pesanError;

  bool isFavorit(int bookId) => daftar.any((b) => b.id == bookId);

  Future<void> muat() async {
    isLoading = true;
    pesanError = null;
    notifyListeners();
    try {
      daftar = await _service.ambil();
    } catch (e) {
      pesanError = ambilPesanError(e);
    }
    isLoading = false;
    notifyListeners();
  }

  /// Tambah / hapus favorit. Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> toggle(BookModel buku) async {
    final sudahFavorit = isFavorit(buku.id);
    try {
      if (sudahFavorit) {
        await _service.hapus(buku.id);
        daftar = daftar.where((b) => b.id != buku.id).toList();
      } else {
        try {
          await _service.tambah(buku.id);
        } on ApiException catch (e) {
          if (e.statusCode != 409) rethrow; // 409 = sudah ada, anggap berhasil
        }
        if (!isFavorit(buku.id)) daftar = [buku, ...daftar];
      }
      notifyListeners();
      return null;
    } catch (e) {
      return ambilPesanError(e);
    }
  }

  void bersihkan() {
    daftar = [];
    pesanError = null;
    notifyListeners();
  }
}

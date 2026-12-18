import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/book_model.dart';
import '../services/api_client.dart';
import '../services/favorite_service.dart';

/// Mengatur daftar buku favorit milik pengguna.
class FavoriteViewModel extends ChangeNotifier {
  // Layanan API untuk mengambil, menambah, dan menghapus buku favorit
  final FavoriteService _service;
  FavoriteViewModel(this._service);

  // Daftar buku favorit pengguna yang sedang login
  List<BookModel> daftar = [];
  bool isLoading = false;
  String? pesanError;

  // Mengecek apakah buku dengan ID tertentu sudah ada di daftar favorit
  bool isFavorit(int bookId) => daftar.any((b) => b.id == bookId);

  // Memuat seluruh buku favorit pengguna dari server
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
        // Jika sudah favorit, hapus dari server dan dari daftar lokal
        await _service.hapus(buku.id);
        daftar = daftar.where((b) => b.id != buku.id).toList();
      } else {
        // Jika belum favorit, tambahkan ke server lalu masukkan ke paling atas daftar lokal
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

  // Mengosongkan daftar favorit di memori (dipakai saat logout)
  void bersihkan() {
    daftar = [];
    pesanError = null;
    notifyListeners();
  }
}

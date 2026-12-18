import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/book_model.dart';
import '../services/book_service.dart';

/// Mengatur halaman detail satu buku.
class BookDetailViewModel extends ChangeNotifier {
  // Layanan buku dan ID buku yang sedang dibuka
  final BookService _service;
  final int bookId;

  BookDetailViewModel(this._service, this.bookId, {BookModel? awal})
      : buku = awal;

  BookModel? buku; // sudah terisi dari daftar, lalu diperbarui dari server
  bool isLoading = false;
  String? pesanError;
  // Penanda apakah ViewModel sudah ditutup agar tidak memanggil notifyListeners lagi
  bool _disposed = false;

  // Memuat detail buku terbaru dari server (termasuk stok dan sinopsis lengkap)
  Future<void> muat() async {
    isLoading = buku == null; // kalau sudah ada data awal, tidak perlu spinner penuh
    pesanError = null;
    _notify();
    try {
      // Ambil detail buku terbaru berdasarkan bookId
      buku = await _service.ambilDetail(bookId);
    } catch (e) {
      // Tampilkan error hanya jika belum ada data buku awal sama sekali
      if (buku == null) pesanError = ambilPesanError(e);
    }
    isLoading = false;
    _notify();
  }

  // Memberi tahu UI hanya jika ViewModel masih aktif (belum di-dispose)
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // Tandai ViewModel sudah ditutup saat halaman detail keluar
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

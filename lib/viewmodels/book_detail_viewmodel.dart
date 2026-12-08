import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/book_model.dart';
import '../services/book_service.dart';

/// Mengatur halaman detail satu buku.
class BookDetailViewModel extends ChangeNotifier {
  final BookService _service;
  final int bookId;

  BookDetailViewModel(this._service, this.bookId, {BookModel? awal})
      : buku = awal;

  BookModel? buku; // sudah terisi dari daftar, lalu diperbarui dari server
  bool isLoading = false;
  String? pesanError;
  bool _disposed = false;

  Future<void> muat() async {
    isLoading = buku == null; // kalau sudah ada data awal, tidak perlu spinner penuh
    pesanError = null;
    _notify();
    try {
      buku = await _service.ambilDetail(bookId);
    } catch (e) {
      if (buku == null) pesanError = ambilPesanError(e);
    }
    isLoading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

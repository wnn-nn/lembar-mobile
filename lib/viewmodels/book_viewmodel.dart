import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/book_model.dart';
import '../models/genre_model.dart';
import '../services/book_service.dart';

/// Mengatur data buku untuk Beranda dan Katalog
/// (pencarian, genre, urutan, filter stok, dan halaman berikutnya).
class BookViewModel extends ChangeNotifier {
  final BookService _service;
  BookViewModel(this._service);

  // Pilihan urutan: kode API -> tulisan di layar
  static const Map<String, String> pilihanUrutan = {
    'newest': 'Terbaru',
    'price_asc': 'Harga Termurah',
    'price_desc': 'Harga Termahal',
    'title_asc': 'Judul A–Z',
  };

  // ---- Beranda
  List<BookModel> bukuBeranda = [];
  int? genreBeranda; // null = Semua
  bool isLoadingBeranda = false;
  String? errorBeranda;

  // ---- Genre
  List<GenreModel> daftarGenre = [];

  // ---- Katalog
  List<BookModel> bukuKatalog = [];
  String kataKunci = '';
  int? genreTerpilih; // null = semua genre
  String urutan = 'newest';
  bool hanyaStokTersedia = false;
  int totalBuku = 0;
  int _halaman = 1;
  bool adaHalamanBerikut = false;
  bool isLoadingKatalog = false;
  bool isLoadingMore = false;
  String? errorKatalog;

  Timer? _timer;

  /// Buku yang tampil di katalog (menerapkan filter "hanya stok tersedia").
  List<BookModel> get bukuKatalogTampil => hanyaStokTersedia
      ? bukuKatalog.where((b) => !b.habis).toList()
      : bukuKatalog;

  /// Jumlah filter aktif untuk label tombol "Filter (n)".
  int get jumlahFilterAktif =>
      (genreTerpilih != null ? 1 : 0) +
      (hanyaStokTersedia ? 1 : 0) +
      (urutan != 'newest' ? 1 : 0);

  bool get adaPencarianAtauFilter =>
      kataKunci.trim().isNotEmpty || genreTerpilih != null || hanyaStokTersedia;

  String? namaGenre(int? id) {
    for (final g in daftarGenre) {
      if (g.id == id) return g.name;
    }
    return null;
  }

  // ------------------------------------------------------------------ beranda
  Future<void> muatBeranda() async {
    isLoadingBeranda = true;
    errorBeranda = null;
    notifyListeners();
    try {
      final hasil = await _service.ambilBuku(
        genreId: genreBeranda,
        sort: 'newest',
        limit: 10,
      );
      bukuBeranda = hasil.books;
    } catch (e) {
      errorBeranda = ambilPesanError(e);
    }
    isLoadingBeranda = false;
    notifyListeners();
  }

  void pilihGenreBeranda(int? genreId) {
    if (genreBeranda == genreId) return;
    genreBeranda = genreId;
    muatBeranda();
  }

  Future<void> muatGenre() async {
    try {
      daftarGenre = await _service.ambilGenre();
      notifyListeners();
    } catch (_) {
      // genre hanya pelengkap filter, kegagalan tidak perlu ditampilkan
    }
  }

  // ------------------------------------------------------------------ katalog
  Future<void> muatKatalog() async {
    isLoadingKatalog = true;
    errorKatalog = null;
    _halaman = 1;
    notifyListeners();
    try {
      final hasil = await _service.ambilBuku(
        q: kataKunci,
        genreId: genreTerpilih,
        sort: urutan,
        page: 1,
        limit: 10,
      );
      bukuKatalog = hasil.books;
      totalBuku = hasil.pagination.total;
      adaHalamanBerikut = hasil.pagination.adaHalamanBerikut;
    } catch (e) {
      errorKatalog = ambilPesanError(e);
      bukuKatalog = [];
      adaHalamanBerikut = false;
    }
    isLoadingKatalog = false;
    notifyListeners();
  }

  /// Memuat halaman berikutnya saat pengguna menggulir sampai bawah.
  Future<void> muatLagi() async {
    if (isLoadingMore || isLoadingKatalog || !adaHalamanBerikut) return;
    isLoadingMore = true;
    notifyListeners();
    try {
      final hasil = await _service.ambilBuku(
        q: kataKunci,
        genreId: genreTerpilih,
        sort: urutan,
        page: _halaman + 1,
        limit: 10,
      );
      _halaman++;
      bukuKatalog = [...bukuKatalog, ...hasil.books];
      adaHalamanBerikut = hasil.pagination.adaHalamanBerikut;
    } catch (_) {
      // gagal memuat halaman lanjutan: biarkan daftar yang sudah ada
    }
    isLoadingMore = false;
    notifyListeners();
  }

  /// Dipanggil saat pengguna mengetik: pencarian jalan 0,4 detik setelah berhenti mengetik.
  void ubahKataKunci(String teks) {
    kataKunci = teks;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), muatKatalog);
    notifyListeners();
  }

  /// Mencari langsung (tombol cari / dari Beranda).
  void cariSekarang(String teks) {
    _timer?.cancel();
    kataKunci = teks;
    muatKatalog();
  }

  /// Menerapkan pilihan dari panel Filter & Urutkan.
  void terapkanFilter({
    required int? genreId,
    required String urutanBaru,
    required bool hanyaStok,
  }) {
    genreTerpilih = genreId;
    urutan = urutanBaru;
    hanyaStokTersedia = hanyaStok;
    muatKatalog();
  }

  void resetPencarianDanFilter() {
    _timer?.cancel();
    kataKunci = '';
    genreTerpilih = null;
    urutan = 'newest';
    hanyaStokTersedia = false;
    muatKatalog();
  }

  /// Dipanggil setelah checkout karena stok buku berubah.
  Future<void> segarkanSemua() async {
    await Future.wait([muatBeranda(), muatKatalog()]);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

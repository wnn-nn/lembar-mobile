import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/book_model.dart';
import '../models/genre_model.dart';
import '../services/book_service.dart';

/// Mengatur data buku untuk Beranda dan Katalog
/// (pencarian, genre, urutan, filter stok, dan halaman berikutnya).
class BookViewModel extends ChangeNotifier {
  // Layanan API untuk mengambil data buku dan genre
  final BookService _service;
  BookViewModel(this._service);

  // Pilihan urutan: kode API -> tulisan di layar
  static const Map<String, String> pilihanUrutan = {
    'newest': 'Default',
    'price_asc': 'Harga Termurah',
    'price_desc': 'Harga Termahal',
    'title_asc': 'Judul A–Z',
  };

  // ---- Beranda
  // Daftar buku terbaru yang tampil di halaman Beranda
  List<BookModel> bukuBeranda = [];
  int? genreBeranda; // null = Semua
  bool isLoadingBeranda = false;
  String? errorBeranda;

  // ---- Genre
  // Daftar seluruh genre buku yang diambil dari server
  List<GenreModel> daftarGenre = [];

  // ---- Katalog
  // State untuk daftar buku, kata kunci pencarian, filter, dan pagination di halaman Katalog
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

  // Timer untuk menunda pencarian saat pengguna masih mengetik (debounce)
  Timer? _timer;

  /// Buku yang tampil di katalog (menerapkan filter "hanya stok tersedia").
  List<BookModel> get bukuKatalogTampil => hanyaStokTersedia
      ? bukuKatalog.where((b) => !b.habis).toList()
      : bukuKatalog;

  /// Jumlah filter aktif untuk label tombol "Filter (n)".
  int get jumlahFilterAktif =>
      (genreTerpilih != null ? 1 : 0) +
      (hanyaStokTersedia ? 1 : 0);

  // Mengecek apakah ada kata kunci pencarian atau filter yang sedang aktif
  bool get adaPencarianAtauFilter =>
      kataKunci.trim().isNotEmpty || genreTerpilih != null || hanyaStokTersedia;

  // Mencari nama genre berdasarkan ID-nya (mengembalikan null jika tidak ditemukan)
  String? namaGenre(int? id) {
    for (final g in daftarGenre) {
      if (g.id == id) return g.name;
    }
    return null;
  }

  // ------------------------------------------------------------------ beranda
  // Mengambil 10 buku terbaru untuk halaman Beranda (bisa difilter per genre)
  Future<void> muatBeranda() async {
    isLoadingBeranda = true;
    errorBeranda = null;
    notifyListeners();
    try {
      // Ambil buku terbaru dari server sesuai genreBeranda yang dipilih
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

  // Mengganti chip genre di Beranda lalu memuat ulang buku Beranda
  void pilihGenreBeranda(int? genreId) {
    if (genreBeranda == genreId) return;
    genreBeranda = genreId;
    muatBeranda();
  }

  // Mengambil daftar genre dari server untuk chip filter
  Future<void> muatGenre() async {
    try {
      daftarGenre = await _service.ambilGenre();
      notifyListeners();
    } catch (_) {
      // genre hanya pelengkap filter, kegagalan tidak perlu ditampilkan
    }
  }

  // ------------------------------------------------------------------ katalog
  // Memuat halaman pertama katalog buku sesuai kata kunci, genre, dan urutan
  Future<void> muatKatalog() async {
    isLoadingKatalog = true;
    errorKatalog = null;
    _halaman = 1;
    notifyListeners();
    try {
      // Ambil halaman pertama dari API buku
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
      // Jika gagal, kosongkan daftar agar layar menampilkan pesan error
      errorKatalog = ambilPesanError(e);
      bukuKatalog = [];
      adaHalamanBerikut = false;
    }
    isLoadingKatalog = false;
    notifyListeners();
  }

  /// Memuat halaman berikutnya saat pengguna menggulir sampai bawah.
  Future<void> muatLagi() async {
    // Jangan muat ulang jika sedang loading atau sudah di halaman terakhir
    if (isLoadingMore || isLoadingKatalog || !adaHalamanBerikut) return;
    isLoadingMore = true;
    notifyListeners();
    try {
      // Ambil halaman selanjutnya lalu gabungkan ke daftar bukuKatalog yang sudah ada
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
    // Batalkan timer sebelumnya agar tidak mengirim request setiap huruf diketik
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

  /// Dipanggil dari "Lihat Semua" di Beranda: katalog ikut memakai genre Beranda.
  void bukaKatalogDariBeranda() {
    // Kalau genre-nya sama, katalog sudah menampilkan daftar yang sesuai
    if (genreTerpilih == genreBeranda) return;
    genreTerpilih = genreBeranda;
    muatKatalog();
  }

  // Menghapus semua pencarian dan mengembalikan filter ke pengaturan awal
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
    // Muat ulang Beranda dan Katalog secara bersamaan
    await Future.wait([muatBeranda(), muatKatalog()]);
  }

  // Hentikan timer pencarian saat ViewModel dibersihkan
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

import 'package:flutter/foundation.dart';

/// Menyimpan tab navigasi bawah yang sedang aktif
/// (0 Beranda, 1 Katalog, 2 Favorit, 3 Keranjang, 4 Profil).
class TabViewModel extends ChangeNotifier {
  // Indeks tab menu bawah yang sedang dibuka saat ini
  int indexAktif = 0;

  /// true = layar Katalog diminta langsung membuka panel Filter & Urutkan
  /// (dipakai tombol filter di Beranda).
  bool bukaFilter = false;

  // Berpindah ke tab menu tertentu berdasarkan indeksnya
  void pilih(int index) {
    if (index == indexAktif) return;
    indexAktif = index;
    notifyListeners();
  }

  // Berpindah ke tab Katalog (indeks 1) sekaligus menandai agar panel filter dibuka
  void bukaFilterDiKatalog() {
    bukaFilter = true;
    indexAktif = 1;
    notifyListeners();
  }

  // Mengatur ulang penanda setelah panel filter selesai dibuka di halaman Katalog
  void filterSudahDibuka() {
    bukaFilter = false;
  }
}

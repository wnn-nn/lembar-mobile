import 'package:flutter/foundation.dart';

/// Menyimpan tab navigasi bawah yang sedang aktif
/// (0 Beranda, 1 Katalog, 2 Favorit, 3 Keranjang, 4 Profil).
class TabViewModel extends ChangeNotifier {
  int indexAktif = 0;

  /// true = layar Katalog diminta langsung membuka panel Filter & Urutkan
  /// (dipakai tombol filter di Beranda).
  bool bukaFilter = false;

  void pilih(int index) {
    if (index == indexAktif) return;
    indexAktif = index;
    notifyListeners();
  }

  void bukaFilterDiKatalog() {
    bukaFilter = true;
    indexAktif = 1;
    notifyListeners();
  }

  void filterSudahDibuka() {
    bukaFilter = false;
  }
}

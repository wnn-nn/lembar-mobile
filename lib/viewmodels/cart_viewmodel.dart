import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/bonus_model.dart';
import '../models/book_model.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../services/cart_service.dart';

/// Mengatur keranjang, petunjuk merchandise bonus, dan checkout simulasi.
class CartViewModel extends ChangeNotifier {
  final CartService _service;
  CartViewModel(this._service);

  CartModel keranjang = const CartModel();
  List<MerchRuleModel> aturanMerch = [];
  bool isLoading = false;
  bool isBekerja = false; // true saat ubah jumlah / hapus / checkout
  String? pesanError;

  List<CartItemModel> get items => keranjang.items;
  int get totalQuantity => keranjang.totalQuantity;
  int get totalHarga => keranjang.totalPrice;
  String? get merchDidapat => keranjang.merchName;

  /// Status bonus merchandise (null kalau aturan belum termuat).
  BonusStatus? get bonus => hitungBonus(totalQuantity, aturanMerch);

  /// Item yang jumlahnya melebihi stok terbaru (dipakai halaman checkout).
  List<CartItemModel> get itemBermasalah =>
      items.where((i) => i.quantity > i.book.stock).toList();

  /// Aturan merchandise bersifat publik, jadi bisa dimuat tanpa login.
  Future<void> muatAturan() async {
    try {
      aturanMerch = await _service.ambilAturanMerch();
      notifyListeners();
    } catch (_) {
      // fitur tambahan, boleh gagal
    }
  }

  /// Nama bonus yang berlaku untuk total [qty] buku (null = belum dapat).
  String? namaBonusUntuk(int qty) {
    String? nama;
    for (final a in aturanMerch) {
      if (qty >= a.minQuantity) nama = a.name;
    }
    return nama;
  }

  /// Menurunkan jumlah item yang melebihi stok (atau menghapusnya kalau stok 0).
  Future<String?> sesuaikanStok() async {
    final masalah = itemBermasalah;
    if (masalah.isEmpty) return null;
    return _jalankan(() async {
      for (final item in masalah) {
        if (item.book.stock <= 0) {
          await _service.hapus(item.id);
        } else {
          await _service.ubahJumlah(item.id, item.book.stock);
        }
      }
    });
  }

  Future<void> muat() async {
    isLoading = true;
    pesanError = null;
    notifyListeners();
    try {
      keranjang = await _service.ambil();
      if (aturanMerch.isEmpty) {
        try {
          aturanMerch = await _service.ambilAturanMerch();
        } catch (_) {
          // aturan merchandise fitur tambahan, boleh gagal
        }
      }
    } catch (e) {
      pesanError = ambilPesanError(e);
    }
    isLoading = false;
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> tambah(BookModel buku, int jumlah) async {
    return _jalankan(() => _service.tambah(buku.id, jumlah));
  }

  Future<String?> ubahJumlah(CartItemModel item, int jumlahBaru) async {
    if (jumlahBaru < 1 || jumlahBaru > item.book.stock) return null;
    return _jalankan(() => _service.ubahJumlah(item.id, jumlahBaru));
  }

  Future<String?> hapus(CartItemModel item) async {
    return _jalankan(() => _service.hapus(item.id));
  }

  /// Menjalankan aksi lalu menyegarkan keranjang.
  Future<String?> _jalankan(Future<void> Function() aksi) async {
    isBekerja = true;
    notifyListeners();
    String? error;
    try {
      await aksi();
      keranjang = await _service.ambil();
      if (aturanMerch.isEmpty) {
        try {
          aturanMerch = await _service.ambilAturanMerch();
        } catch (_) {}
      }
    } catch (e) {
      error = ambilPesanError(e);
    }
    isBekerja = false;
    notifyListeners();
    return error;
  }

  /// Checkout simulasi. Mengembalikan pesanan kalau berhasil; kalau gagal
  /// pesan error tersimpan di [pesanError].
  Future<OrderModel?> checkout() async {
    isBekerja = true;
    pesanError = null;
    notifyListeners();
    OrderModel? pesanan;
    try {
      pesanan = await _service.checkout();
      keranjang = const CartModel(); // keranjang dikosongkan
    } catch (e) {
      pesanError = ambilPesanError(e);
    }
    isBekerja = false;
    notifyListeners();
    return pesanan;
  }

  void bersihkan() {
    keranjang = const CartModel();
    pesanError = null;
    notifyListeners();
  }
}

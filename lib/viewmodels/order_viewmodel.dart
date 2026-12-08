import 'package:flutter/foundation.dart';

import '../core/error_helper.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

/// Mengatur riwayat pesanan pengguna.
class OrderViewModel extends ChangeNotifier {
  final OrderService _service;
  OrderViewModel(this._service);

  List<OrderModel> daftar = [];
  bool isLoading = false;
  String? pesanError;

  Future<void> muat() async {
    isLoading = true;
    pesanError = null;
    notifyListeners();
    try {
      daftar = await _service.ambilRiwayat();
    } catch (e) {
      pesanError = ambilPesanError(e);
    }
    isLoading = false;
    notifyListeners();
  }

  /// Dipakai FutureBuilder di halaman detail pesanan.
  Future<OrderModel> ambilDetail(int id) => _service.ambilDetail(id);

  void bersihkan() {
    daftar = [];
    pesanError = null;
    notifyListeners();
  }
}

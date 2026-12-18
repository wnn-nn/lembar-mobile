import '../core/json_helper.dart';

/// Satu buku di dalam pesanan (tabel order_items).
/// Judul dan harga disalin saat pesanan dibuat, jadi riwayat tidak berubah.
class OrderItemModel {
  // ID buku asal (bisa null jika buku sudah dihapus dari katalog).
  final int? bookId;
  // Judul buku saat transaksi terjadi.
  final String title;
  // Harga satuan buku saat transaksi terjadi.
  final int price;
  // Jumlah buku yang dibeli pada item ini.
  final int quantity;

  const OrderItemModel({
    this.bookId,
    required this.title,
    required this.price,
    required this.quantity,
  });

  // Mengubah JSON satu item pesanan menjadi objek OrderItemModel.
  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      bookId: toIntOrNull(json['book_id']),
      // Ambil judul dari 'book_title' atau 'title' sebagai cadangan.
      title: toStr(json['book_title'] ?? json['title']),
      price: toInt(json['price']),
      quantity: toInt(json['quantity'], 1),
    );
  }

  // Hitung total harga item pesanan ini (harga x jumlah).
  int get subtotal => price * quantity;
}

/// Satu pesanan (tabel orders).
class OrderModel {
  // ID unik pesanan di database.
  final int id;
  // Total harga seluruh pesanan.
  final int totalPrice;
  // Total jumlah buku dalam pesanan.
  final int totalQuantity;
  // Nama merchandise bonus yang didapat (jika ada).
  final String? merchName;
  // Waktu pesanan dibuat.
  final DateTime? createdAt;
  // Daftar rincian buku yang dibeli di pesanan ini.
  final List<OrderItemModel> items;

  /// Nomor pesanan untuk ditampilkan, contoh: #LMB-2026-014
  String get nomor {
    // Ambil tahun dari waktu pesanan dibuat, atau tahun sekarang jika kosong.
    final tahun = (createdAt ?? DateTime.now()).toLocal().year;
    // Format ID menjadi minimal 3 digit dengan awalan angka nol (misal 014).
    return '#LMB-$tahun-${id.toString().padLeft(3, '0')}';
  }

  const OrderModel({
    required this.id,
    required this.totalPrice,
    required this.totalQuantity,
    this.merchName,
    this.createdAt,
    this.items = const [],
  });

  // Mengubah JSON pesanan dari API menjadi objek OrderModel.
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // Ubah setiap item di array 'items' menjadi OrderItemModel.
    final items = toList(json['items'])
        .map((e) => OrderItemModel.fromJson(toMap(e)))
        .toList();
    // Ambil nama merchandise bonus jika ada.
    final merch = toStr(json['merch_name']);

    return OrderModel(
      id: toInt(json['id']),
      // Jika total harga tidak dikirim server, hitung manual dari penjumlahan subtotal item.
      totalPrice: json['total_price'] != null
          ? toInt(json['total_price'])
          : items.fold<int>(0, (a, b) => a + b.subtotal),
      // Jika total jumlah buku tidak dikirim server, hitung manual dari item.
      totalQuantity: json['total_quantity'] != null
          ? toInt(json['total_quantity'])
          : items.fold<int>(0, (a, b) => a + b.quantity),
      // Simpan null jika nama merchandise kosong.
      merchName: merch.isEmpty ? null : merch,
      createdAt: toTanggal(json['created_at']),
      items: items,
    );
  }
}

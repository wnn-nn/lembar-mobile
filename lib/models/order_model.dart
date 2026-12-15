import '../core/json_helper.dart';

/// Satu buku di dalam pesanan (tabel order_items).
/// Judul dan harga disalin saat pesanan dibuat, jadi riwayat tidak berubah.
class OrderItemModel {
  final int? bookId;
  final String title;
  final int price;
  final int quantity;

  const OrderItemModel({
    this.bookId,
    required this.title,
    required this.price,
    required this.quantity,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      bookId: toIntOrNull(json['book_id']),
      title: toStr(json['book_title'] ?? json['title']),
      price: toInt(json['price']),
      quantity: toInt(json['quantity'], 1),
    );
  }

  int get subtotal => price * quantity;
}

/// Satu pesanan (tabel orders).
class OrderModel {
  final int id;
  final int totalPrice;
  final int totalQuantity;
  final String? merchName;
  final DateTime? createdAt;
  final List<OrderItemModel> items;

  /// Nomor pesanan untuk ditampilkan, contoh: #LMB-2026-014
  String get nomor {
    final tahun = (createdAt ?? DateTime.now()).toLocal().year;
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

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final items = toList(json['items'])
        .map((e) => OrderItemModel.fromJson(toMap(e)))
        .toList();
    final merch = toStr(json['merch_name']);

    return OrderModel(
      id: toInt(json['id']),
      totalPrice: json['total_price'] != null
          ? toInt(json['total_price'])
          : items.fold<int>(0, (a, b) => a + b.subtotal),
      totalQuantity: json['total_quantity'] != null
          ? toInt(json['total_quantity'])
          : items.fold<int>(0, (a, b) => a + b.quantity),
      merchName: merch.isEmpty ? null : merch,
      createdAt: toTanggal(json['created_at']),
      items: items,
    );
  }
}

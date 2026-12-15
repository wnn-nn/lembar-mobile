import '../core/json_helper.dart';
import 'book_model.dart';

/// Satu baris isi keranjang (tabel cart_items).
class CartItemModel {
  final int id; // id baris keranjang (dipakai untuk ubah / hapus)
  final BookModel book;
  final int quantity;

  const CartItemModel({
    required this.id,
    required this.book,
    required this.quantity,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final bookId = toInt(json['book_id']);
    BookModel book;
    if (json['book'] is Map) {
      // bentuk yang diharapkan: { id, book_id, quantity, book: {...} }
      book = BookModel.fromJson(toMap(json['book']));
    } else {
      // cadangan: data buku langsung ada di baris keranjang
      book = BookModel.fromJson(json).copyWith(id: bookId);
    }
    return CartItemModel(
      id: toInt(json['item_id'] ?? json['id']),
      book: book,
      quantity: toInt(json['quantity'], 1),
    );
  }

  int get subtotal => book.price * quantity;
}

/// Isi keranjang + total + merchandise bonus yang sedang berlaku.
class CartModel {
  final List<CartItemModel> items;
  final int totalQuantity;
  final int totalPrice;
  final String? merchName;

  const CartModel({
    this.items = const [],
    this.totalQuantity = 0,
    this.totalPrice = 0,
    this.merchName,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final items = toList(json['items'])
        .map((e) => CartItemModel.fromJson(toMap(e)))
        .toList();

    // Kalau Back-End tidak mengirim total, hitung sendiri.
    final totalQty = json['total_quantity'] != null
        ? toInt(json['total_quantity'])
        : items.fold<int>(0, (a, b) => a + b.quantity);
    final totalHarga = json['total_price'] != null
        ? toInt(json['total_price'])
        : items.fold<int>(0, (a, b) => a + b.subtotal);

    // merch bisa berupa objek {merch_name / name}, teks, atau kosong
    String? merch;
    final m = json['merchandise'] ?? json['merch'] ?? json['merch_name'];
    if (m is Map) {
      merch = toStr(m['name'] ?? m['merch_name']);
    } else if (m != null) {
      merch = m.toString();
    }
    if (merch != null && merch.isEmpty) merch = null;

    return CartModel(
      items: items,
      totalQuantity: totalQty,
      totalPrice: totalHarga,
      merchName: merch,
    );
  }
}

/// Aturan merchandise bonus (tabel merch_rules).
class MerchRuleModel {
  final int minQuantity;
  final String name;

  const MerchRuleModel({required this.minQuantity, required this.name});

  factory MerchRuleModel.fromJson(Map<String, dynamic> json) {
    return MerchRuleModel(
      minQuantity: toInt(json['min_quantity']),
      name: toStr(json['merch_name'] ?? json['name']),
    );
  }
}

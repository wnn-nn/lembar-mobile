import '../core/json_helper.dart';
import 'book_model.dart';

/// Satu baris isi keranjang (tabel cart_items).
class CartItemModel {
  // ID unik baris item di keranjang (dipakai untuk endpoint ubah jumlah atau hapus).
  final int id; // id baris keranjang (dipakai untuk ubah / hapus)
  // Data lengkap buku yang dimasukkan ke keranjang.
  final BookModel book;
  // Jumlah eksemplar buku yang dipilih.
  final int quantity;

  const CartItemModel({
    required this.id,
    required this.book,
    required this.quantity,
  });

  // Mengubah JSON satu baris keranjang menjadi objek CartItemModel.
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    // Ambil ID buku sebagai cadangan jika objek 'book' terpisah tidak dikirim.
    final bookId = toInt(json['book_id']);
    BookModel book;
    if (json['book'] is Map) {
      // bentuk yang diharapkan: { id, book_id, quantity, book: {...} }
      book = BookModel.fromJson(toMap(json['book']));
    } else {
      // cadangan: data buku langsung ada di baris keranjang
      book = BookModel.fromJson(json).copyWith(id: bookId);
    }
    // Kembalikan item keranjang dengan jumlah minimal 1 jika field quantity kosong.
    return CartItemModel(
      id: toInt(json['item_id'] ?? json['id']),
      book: book,
      quantity: toInt(json['quantity'], 1),
    );
  }

  // Hitung total harga untuk satu baris buku ini (harga satuan x jumlah).
  int get subtotal => book.price * quantity;
}

/// Isi keranjang + total + merchandise bonus yang sedang berlaku.
class CartModel {
  // Daftar seluruh item buku di dalam keranjang.
  final List<CartItemModel> items;
  // Total keseluruhan jumlah buku di keranjang.
  final int totalQuantity;
  // Total harga seluruh buku di keranjang.
  final int totalPrice;
  // Nama merchandise bonus yang berhak didapat (null jika belum dapat).
  final String? merchName;

  const CartModel({
    this.items = const [],
    this.totalQuantity = 0,
    this.totalPrice = 0,
    this.merchName,
  });

  // Mengubah JSON respons keranjang dari API menjadi objek CartModel.
  factory CartModel.fromJson(Map<String, dynamic> json) {
    // Ubah setiap elemen array 'items' menjadi CartItemModel.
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
    // Cari informasi merchandise dari beberapa kemungkinan nama field JSON.
    final m = json['merchandise'] ?? json['merch'] ?? json['merch_name'];
    if (m is Map) {
      merch = toStr(m['name'] ?? m['merch_name']);
    } else if (m != null) {
      merch = m.toString();
    }
    // Jika string merchandise kosong, ubah menjadi null agar dianggap belum dapat bonus.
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
  // Jumlah minimal buku yang harus dibeli untuk mendapatkan bonus ini.
  final int minQuantity;
  // Nama hadiah merchandise (misalnya Pembatas Buku, Tote Bag).
  final String name;

  const MerchRuleModel({required this.minQuantity, required this.name});

  // Mengubah JSON aturan bonus menjadi objek MerchRuleModel.
  factory MerchRuleModel.fromJson(Map<String, dynamic> json) {
    return MerchRuleModel(
      minQuantity: toInt(json['min_quantity']),
      name: toStr(json['merch_name'] ?? json['name']),
    );
  }
}

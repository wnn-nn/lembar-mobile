import '../core/json_helper.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import 'api_client.dart';

/// Endpoint keranjang, aturan merchandise, dan checkout.
class CartService {
  // Client API untuk komunikasi dengan endpoint keranjang
  final ApiClient _api;
  CartService(this._api);

  /// GET /api/cart
  Future<CartModel> ambil() async {
    // Ambil isi keranjang pengguna saat ini dari server
    final res = await _api.get('/cart');
    return CartModel.fromJson(toMap(res.data));
  }

  /// POST /api/cart  (buku yang sama -> quantity bertambah)
  Future<void> tambah(int bookId, int quantity) async {
    // Tambahkan buku dan jumlahnya ke keranjang
    await _api.post('/cart', body: {'book_id': bookId, 'quantity': quantity});
  }

  /// PATCH /api/cart/:itemId
  Future<void> ubahJumlah(int itemId, int quantity) async {
    // Perbarui jumlah pembelian untuk item keranjang tertentu
    await _api.patch('/cart/$itemId', body: {'quantity': quantity});
  }

  /// DELETE /api/cart/:itemId
  Future<void> hapus(int itemId) async {
    // Hapus satu item dari keranjang berdasarkan ID item-nya
    await _api.delete('/cart/$itemId');
  }

  /// GET /api/merch-rules
  Future<List<MerchRuleModel>> ambilAturanMerch() async {
    // Ambil daftar aturan bonus merchandise dari server
    final res = await _api.get('/merch-rules');
    // Ubah respons menjadi daftar MerchRuleModel
    final aturan =
        toList(res.data).map((e) => MerchRuleModel.fromJson(toMap(e))).toList();
    // Urutkan dari minimal pembelian terkecil ke terbesar
    aturan.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));
    return aturan;
  }

  /// POST /api/checkout
  Future<OrderModel> checkout() async {
    // Proses checkout seluruh isi keranjang menjadi pesanan baru
    final res = await _api.post('/checkout');
    final data = toMap(res.data);
    // ringkasan pesanan bisa langsung di data, atau di data.order
    return OrderModel.fromJson(data['order'] is Map ? toMap(data['order']) : data);
  }
}

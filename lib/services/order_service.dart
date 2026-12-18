import '../core/json_helper.dart';
import '../models/order_model.dart';
import 'api_client.dart';

/// Endpoint riwayat pesanan: /api/orders
class OrderService {
  // Client API untuk mengambil data riwayat pesanan
  final ApiClient _api;
  OrderService(this._api);

  /// GET /api/orders?page=&limit=  (terbaru lebih dulu)
  Future<List<OrderModel>> ambilRiwayat({int page = 1, int limit = 50}) async {
    // Minta daftar pesanan pengguna sesuai halaman dan batas data
    final res =
        await _api.get('/orders', query: {'page': '$page', 'limit': '$limit'});
    final data = res.data;
    // Ambil daftar pesanan baik jika langsung berupa list maupun di dalam data.orders
    final daftar = data is List ? data : toList(toMap(data)['orders']);
    // Ubah setiap item JSON menjadi objek OrderModel
    return daftar.map((e) => OrderModel.fromJson(toMap(e))).toList();
  }

  /// GET /api/orders/:id
  Future<OrderModel> ambilDetail(int id) async {
    // Ambil rincian satu pesanan berdasarkan ID pesanan
    final res = await _api.get('/orders/$id');
    return OrderModel.fromJson(toMap(res.data));
  }
}

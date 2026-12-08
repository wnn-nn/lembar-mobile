import '../core/json_helper.dart';
import '../models/order_model.dart';
import 'api_client.dart';

/// Endpoint riwayat pesanan: /api/orders
class OrderService {
  final ApiClient _api;
  OrderService(this._api);

  /// GET /api/orders?page=&limit=  (terbaru lebih dulu)
  Future<List<OrderModel>> ambilRiwayat({int page = 1, int limit = 50}) async {
    final res =
        await _api.get('/orders', query: {'page': '$page', 'limit': '$limit'});
    final data = res.data;
    final daftar = data is List ? data : toList(toMap(data)['orders']);
    return daftar.map((e) => OrderModel.fromJson(toMap(e))).toList();
  }

  /// GET /api/orders/:id
  Future<OrderModel> ambilDetail(int id) async {
    final res = await _api.get('/orders/$id');
    return OrderModel.fromJson(toMap(res.data));
  }
}

import '../core/json_helper.dart';

/// Info halaman dari respons GET /api/books.
class PaginationModel {
  final int page;
  final int limit;
  final int total;
  final int totalPage;

  const PaginationModel({
    this.page = 1,
    this.limit = 10,
    this.total = 0,
    this.totalPage = 1,
  });

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      page: toInt(json['page'], 1),
      limit: toInt(json['limit'], 10),
      total: toInt(json['total']),
      totalPage: toInt(json['total_page'], 1),
    );
  }

  bool get adaHalamanBerikut => page < totalPage;
}

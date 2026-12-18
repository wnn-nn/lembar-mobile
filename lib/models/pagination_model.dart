import '../core/json_helper.dart';

/// Info halaman dari respons GET /api/books.
class PaginationModel {
  // Nomor halaman yang sedang dibuka saat ini.
  final int page;
  // Jumlah maksimal data per halaman.
  final int limit;
  // Total keseluruhan data buku yang tersedia di server.
  final int total;
  // Total jumlah halaman yang tersedia.
  final int totalPage;

  const PaginationModel({
    this.page = 1,
    this.limit = 10,
    this.total = 0,
    this.totalPage = 1,
  });

  // Mengubah JSON metadata paginasi menjadi objek PaginationModel.
  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      page: toInt(json['page'], 1),
      limit: toInt(json['limit'], 10),
      total: toInt(json['total']),
      totalPage: toInt(json['total_page'], 1),
    );
  }

  // Bernilai true jika masih ada halaman selanjutnya yang bisa dimuat.
  bool get adaHalamanBerikut => page < totalPage;
}

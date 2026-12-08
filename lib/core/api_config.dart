/// Pengaturan koneksi ke Back-End.
class ApiConfig {
  /// true  = pakai data contoh di dalam aplikasi (Back-End belum siap / demo offline)
  /// false = pakai REST API Back-End sungguhan (lihat baseUrl di bawah)
  static const bool pakaiDataContoh = true;

  /// Alamat dasar API (sudah termasuk prefiks /api).
  /// - Emulator Android  : http://10.0.2.2:3000/api  (10.0.2.2 = localhost laptop)
  /// - HP asli (satu WiFi): http://IP-LAPTOP:3000/api
  /// - Setelah deploy     : https://nama-backend.up.railway.app/api
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  /// Batas waktu menunggu respons server.
  static const Duration batasWaktu = Duration(seconds: 15);

  /// Isi header Authorization. Dokumen Sprint 2 hanya menulis "berisi token".
  /// Konfirmasi ke Back-End: kalau mereka memakai "Bearer <token>" biarkan true,
  /// kalau hanya "<token>" ubah menjadi false.
  static const bool pakaiAwalanBearer = true;

  static String headerAuth(String token) =>
      pakaiAwalanBearer ? 'Bearer $token' : token;
}

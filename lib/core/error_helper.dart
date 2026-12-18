import '../services/api_client.dart';

/// Mengubah error apa pun menjadi kalimat yang ramah untuk pengguna.
/// Kalau ada pesan per field (status 422), semuanya digabung.
String ambilPesanError(Object error) {
  // Jika error berasal dari respons API, ambil detail pesannya.
  if (error is ApiException) {
    // Jika ada error validasi per kolom, gabungkan semua pesan dengan baris baru.
    if (error.fieldErrors.isNotEmpty) return error.fieldErrors.values.join('\n');
    // Kalau tidak ada error per kolom, kembalikan pesan utama dari server.
    return error.message;
  }
  // Pesan bawaan jika terjadi error lain yang tidak terduga.
  return 'Terjadi kesalahan. Silakan coba lagi.';
}

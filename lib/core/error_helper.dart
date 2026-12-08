import '../services/api_client.dart';

/// Mengubah error apa pun menjadi kalimat yang ramah untuk pengguna.
/// Kalau ada pesan per field (status 422), semuanya digabung.
String ambilPesanError(Object error) {
  if (error is ApiException) {
    if (error.fieldErrors.isNotEmpty) return error.fieldErrors.values.join('\n');
    return error.message;
  }
  return 'Terjadi kesalahan. Silakan coba lagi.';
}

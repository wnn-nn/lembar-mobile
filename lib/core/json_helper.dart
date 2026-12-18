/// Fungsi bantu agar pembacaan JSON aman walaupun tipe datanya
/// berbeda sedikit (misalnya angka dikirim sebagai teks "25000").
// Ubah nilai dinamis menjadi int, atau pakai nilai cadangan jika gagal.
int toInt(dynamic nilai, [int cadangan = 0]) => toIntOrNull(nilai) ?? cadangan;

// Ubah nilai dinamis menjadi int, atau kembalikan null jika tidak bisa diubah.
int? toIntOrNull(dynamic nilai) {
  // Jika sudah bertipe int, langsung kembalikan.
  if (nilai is int) return nilai;
  // Jika bertipe angka desimal (num/double), bulatkan ke int.
  if (nilai is num) return nilai.toInt();
  // Jika berupa teks, coba parsing sebagai int atau double lalu ambil bagian bulatnya.
  if (nilai is String) return int.tryParse(nilai) ?? double.tryParse(nilai)?.toInt();
  return null;
}

// Ubah nilai dinamis menjadi String, atau pakai teks cadangan jika bernilai null.
String toStr(dynamic nilai, [String cadangan = '']) =>
    nilai == null ? cadangan : nilai.toString();

// Ubah nilai teks/dinamis menjadi objek DateTime, atau null jika format tidak valid.
DateTime? toTanggal(dynamic nilai) =>
    nilai == null ? null : DateTime.tryParse(nilai.toString());

// Pastikan nilai berupa Map<String, dynamic>; jika bukan, kembalikan Map kosong.
Map<String, dynamic> toMap(dynamic nilai) =>
    nilai is Map ? Map<String, dynamic>.from(nilai) : <String, dynamic>{};

// Pastikan nilai berupa List; jika bukan, kembalikan List kosong.
List<dynamic> toList(dynamic nilai) => nilai is List ? nilai : <dynamic>[];

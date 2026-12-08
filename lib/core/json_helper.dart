/// Fungsi bantu agar pembacaan JSON aman walaupun tipe datanya
/// berbeda sedikit (misalnya angka dikirim sebagai teks "25000").
int toInt(dynamic nilai, [int cadangan = 0]) => toIntOrNull(nilai) ?? cadangan;

int? toIntOrNull(dynamic nilai) {
  if (nilai is int) return nilai;
  if (nilai is num) return nilai.toInt();
  if (nilai is String) return int.tryParse(nilai) ?? double.tryParse(nilai)?.toInt();
  return null;
}

String toStr(dynamic nilai, [String cadangan = '']) =>
    nilai == null ? cadangan : nilai.toString();

DateTime? toTanggal(dynamic nilai) =>
    nilai == null ? null : DateTime.tryParse(nilai.toString());

Map<String, dynamic> toMap(dynamic nilai) =>
    nilai is Map ? Map<String, dynamic>.from(nilai) : <String, dynamic>{};

List<dynamic> toList(dynamic nilai) => nilai is List ? nilai : <dynamic>[];

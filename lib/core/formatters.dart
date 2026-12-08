/// Mengubah 25000 menjadi "Rp 25.000".
String formatRupiah(int nominal) {
  final angka = nominal.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (Match m) => '${m[1]}.',
      );
  return 'Rp $angka';
}

const List<String> _namaBulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Mengubah tanggal menjadi "5 Des 2026".
String formatTanggal(DateTime? tanggal) {
  if (tanggal == null) return '-';
  final lokal = tanggal.toLocal();
  return '${lokal.day} ${_namaBulan[lokal.month - 1]} ${lokal.year}';
}

/// Mengubah tanggal menjadi "7 Des 2026, 14:20 WIB" (jam sesuai zona waktu perangkat).
String formatTanggalJam(DateTime? tanggal) {
  if (tanggal == null) return '-';
  final lokal = tanggal.toLocal();
  final jam = lokal.hour.toString().padLeft(2, '0');
  final menit = lokal.minute.toString().padLeft(2, '0');
  return '${formatTanggal(lokal)}, $jam:$menit WIB';
}

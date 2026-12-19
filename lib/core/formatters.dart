/// Mengubah 25000 menjadi "Rp 25.000".
String formatRupiah(int nominal) {
  // Sisipkan titik pemisah ribuan setiap 3 digit angka dari belakang.
  final angka = nominal.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (Match m) => '${m[1]}.',
      );
  // Tambahkan awalan "Rp " di depan angka yang sudah diformat.
  return 'Rp $angka';
}

// Singkatan nama bulan dalam bahasa Indonesia untuk format tanggal.
const List<String> _namaBulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Mengubah tanggal menjadi "5 Des 2026".
String formatTanggal(DateTime? tanggal) {
  // Jika tanggal kosong, tampilkan tanda strip.
  if (tanggal == null) return '-';
  // Ubah waktu dari UTC/server ke zona waktu lokal perangkat HP.
  final lokal = tanggal.toLocal();
  // Susun format "hari bulan tahun".
  return '${lokal.day} ${_namaBulan[lokal.month - 1]} ${lokal.year}';
}

/// Mengubah tanggal menjadi "7 Des 2026, 14:20 WIB" (jam sesuai zona waktu perangkat).
String formatTanggalJam(DateTime? tanggal) {
  // Jika tanggal kosong, tampilkan tanda strip.
  if (tanggal == null) return '-';
  // Ubah ke zona waktu lokal perangkat.
  final lokal = tanggal.toLocal();
  // Pastikan jam dan menit selalu 2 digit (misal "08" bukan "8").
  final jam = lokal.hour.toString().padLeft(2, '0');
  final menit = lokal.minute.toString().padLeft(2, '0');
  // Gabungkan tanggal dengan jam dan menit.
  return '${formatTanggal(lokal)}, $jam:$menit WIB';
}

/// Sama dengan aturan email di Web: teks@teks.teks, tanpa spasi.
final RegExp _polaEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Mengembalikan true jika (email)) berformat valid.
bool emailValid(String email) => _polaEmail.hasMatch(email.trim());

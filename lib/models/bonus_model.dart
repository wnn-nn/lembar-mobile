import 'dart:math';

import 'cart_model.dart';

/// Status bonus merchandise untuk tampilan pelacak bonus (3 state berjenjang).
/// Hanya hadiah tier tertinggi yang berlaku (tidak digabung).
class BonusStatus {
  // Judul utama kartu pelacak bonus.
  final String judul; // contoh: "Bonus Bookmark Aktif! (3/5 Buku)"
  // Teks label kecil (chip) untuk menandai tier bonus saat ini.
  final String chip; // contoh: "Tier 1" / "Belum Ada Bonus"
  // Kalimat ajakan atau ucapan selamat sesuai jumlah buku di keranjang.
  final String pesan;
  // Catatan tambahan aturan bonus di bagian bawah kartu (opsional).
  final String? catatan;
  // Nilai kemajuan progress bar dari 0.0 sampai 1.0.
  final double progres; // 0.0 - 1.0
  // Penanda apakah user sudah mencapai tier bonus paling tinggi.
  final bool tertinggi; // sudah di tier paling atas
  // Angka urutan tier saat ini (0 berarti belum mendapat bonus).
  final int tier; // 0 = belum dapat

  const BonusStatus({
    required this.judul,
    required this.chip,
    required this.pesan,
    this.catatan,
    required this.progres,
    required this.tertinggi,
    required this.tier,
  });
}

/// Menghitung bonus dari total quantity di keranjang.
/// [aturan] harus terurut naik berdasarkan minQuantity.
BonusStatus? hitungBonus(int qty, List<MerchRuleModel> aturan) {
  // Jika belum ada aturan merchandise dari server, tidak ada bonus yang ditampilkan.
  if (aturan.isEmpty) return null;

  // Simpan aturan yang sudah terpenuhi (saatIni) dan target aturan berikutnya (berikut).
  MerchRuleModel? saatIni;
  MerchRuleModel? berikut;
  var tier = 0;
  // Periksa setiap aturan dari tier terendah ke tertinggi.
  for (var i = 0; i < aturan.length; i++) {
    final a = aturan[i];
    // Jika jumlah buku mencukupi syarat minimal, catat sebagai bonus aktif sementara.
    if (qty >= a.minQuantity) {
      saatIni = a;
      tier = i + 1;
    } else {
      // Jika belum tercapai, simpan aturan pertama yang belum tercapai sebagai target berikutnya.
      berikut ??= a;
    }
  }

  // Kondisi 1: jumlah buku belum memenuhi syarat bonus tier pertama.
  if (saatIni == null) {
    final b = berikut!;
    return BonusStatus(
      judul: 'Belum Ada Bonus ($qty/${b.minQuantity} Buku)',
      chip: 'Belum Ada Bonus',
      pesan:
          'Tambah ${b.minQuantity - qty} buku lagi untuk mendapatkan gratis ${b.name}!',
      catatan:
          'Aturan: ${aturan.map((a) => '≥ ${a.minQuantity} buku → ${a.name}').join(' • ')} (hanya hadiah tertinggi berlaku)',
      // Hitung persentase progres menuju tier pertama dan batasi antara 0.0 - 1.0.
      progres: (qty / b.minQuantity).clamp(0.0, 1.0),
      tertinggi: false,
      tier: 0,
    );
  }

  // Kondisi 2: sudah dapat bonus, tapi masih ada tier lebih tinggi yang bisa dikejar.
  if (berikut != null) {
    return BonusStatus(
      judul: 'Bonus ${saatIni.name} Aktif! ($qty/${berikut.minQuantity} Buku)',
      chip: 'Tier $tier',
      pesan:
          'Tambah ${berikut.minQuantity - qty} buku lagi untuk upgrade ke ${berikut.name}!',
      catatan: '(Hanya 1 hadiah tertinggi yang berlaku)',
      // Hitung persentase progres menuju tier berikutnya.
      progres: (qty / berikut.minQuantity).clamp(0.0, 1.0),
      tertinggi: false,
      tier: tier,
    );
  }

  // Kondisi 3: user sudah mencapai tier bonus tertinggi yang tersedia.
  return BonusStatus(
    judul:
        'Hadiah Tertinggi Terbuka! (${min(qty, saatIni.minQuantity)}/${saatIni.minQuantity} Buku)',
    chip: saatIni.name,
    pesan: 'Gratis 1× ${saatIni.name}!',
    catatan: 'Hadiah tertinggi berlaku (menggantikan bonus tier sebelumnya).',
    progres: 1.0,
    tertinggi: true,
    tier: tier,
  );
}

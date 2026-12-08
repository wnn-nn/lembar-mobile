import 'dart:math';

import 'cart_model.dart';

/// Status bonus merchandise untuk tampilan pelacak bonus (3 state berjenjang).
/// Hanya hadiah tier tertinggi yang berlaku (tidak digabung).
class BonusStatus {
  final String judul; // contoh: "Bonus Bookmark Aktif! (3/5 Buku)"
  final String chip; // contoh: "Tier 1" / "Belum Ada Bonus"
  final String pesan;
  final String? catatan;
  final double progres; // 0.0 - 1.0
  final bool tertinggi; // sudah di tier paling atas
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
  if (aturan.isEmpty) return null;

  MerchRuleModel? saatIni;
  MerchRuleModel? berikut;
  var tier = 0;
  for (var i = 0; i < aturan.length; i++) {
    final a = aturan[i];
    if (qty >= a.minQuantity) {
      saatIni = a;
      tier = i + 1;
    } else {
      berikut ??= a;
    }
  }

  if (saatIni == null) {
    final b = berikut!;
    return BonusStatus(
      judul: 'Belum Ada Bonus ($qty/${b.minQuantity} Buku)',
      chip: 'Belum Ada Bonus',
      pesan:
          'Tambah ${b.minQuantity - qty} buku lagi untuk mendapatkan gratis ${b.name}!',
      catatan:
          'Aturan: ${aturan.map((a) => '≥ ${a.minQuantity} buku → ${a.name}').join(' • ')} (hanya hadiah tertinggi berlaku)',
      progres: (qty / b.minQuantity).clamp(0.0, 1.0),
      tertinggi: false,
      tier: 0,
    );
  }

  if (berikut != null) {
    return BonusStatus(
      judul: 'Bonus ${saatIni.name} Aktif! ($qty/${berikut.minQuantity} Buku)',
      chip: 'Tier $tier',
      pesan:
          'Tambah ${berikut.minQuantity - qty} buku lagi untuk upgrade ke ${berikut.name}!',
      catatan: '(Hanya 1 hadiah tertinggi yang berlaku)',
      progres: (qty / berikut.minQuantity).clamp(0.0, 1.0),
      tertinggi: false,
      tier: tier,
    );
  }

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

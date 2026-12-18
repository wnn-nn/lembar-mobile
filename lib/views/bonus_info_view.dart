import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/cart_model.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'widgets/common_widgets.dart';

/// Bonus Merchandise (M22): penjelasan tier dan ketentuan bonus.
/// Aturan diambil dari GET /api/merch-rules (lewat CartViewModel).
class BonusInfoView extends StatelessWidget {
  const BonusInfoView({super.key});

  // Keterangan tier (teks promosi dari desain; Back-End hanya mengirim nama & jumlah)
  static const List<String> _keterangan = [
    'Pembatas buku art-paper motif Fanning Pages edisi kolektor pembaca Lembar.',
    'Tote bag kanvas premium cetak logo Mark 3 Lembar untuk membawa koleksi novelmu.',
  ];

  @override
  Widget build(BuildContext context) {
    // Pantau data keranjang untuk melihat jumlah buku dan aturan bonus
    final cart = context.watch<CartViewModel>();
    // Pakai aturan bonus dari server jika ada, atau pakai aturan bawaan jika kosong
    final aturan = cart.aturanMerch.isNotEmpty
        ? cart.aturanMerch
        : const [
            MerchRuleModel(minQuantity: 3, name: 'Bookmark Eksklusif Lembar'),
            MerchRuleModel(minQuantity: 5, name: 'Canvas Tote Bag Lembar'),
          ];
    // Ambil total jumlah buku di keranjang saat ini
    final qty = cart.totalQuantity;
    // Ambil nomor tier bonus yang sedang aktif (0 jika belum dapat)
    final tierAktif = cart.bonus?.tier ?? 0;
    // Ambil batas minimal buku untuk tier pertama
    final pertama = aturan.first.minQuantity;

    // Buat teks rentang jumlah buku untuk setiap kartu tier
    String rentang(int i) {
      final a = aturan[i];
      // Jika tier terakhir, tampilkan tanda >=; jika bukan, tampilkan rentang sampai sebelum tier berikutnya
      return i == aturan.length - 1
          ? '≥ ${a.minQuantity} BUKU'
          : '${a.minQuantity} – ${aturan[i + 1].minQuantity - 1} BUKU';
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Header berwarna utama di bagian atas layar
          Container(
            width: double.infinity,
            color: AppColors.primary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Baris tombol kembali dan judul halaman
                    Row(
                      children: [
                        IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          // Tutup halaman ini saat tombol kembali ditekan
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text('Bonus Merchandise',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                      ],
                    ),
                    // Judul besar promosi bonus merchandise
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Kumpulkan Buku,',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800)),
                          const Text('Raih Hadiah Eksklusif!',
                              style: TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          const Text(
                              'Otomatis dihitung dari total qty buku di keranjang.',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Daftar kartu penjelasan tier bonus yang bisa digulir
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Kartu kondisi saat jumlah buku belum memenuhi batas bonus
                KartuPutih(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Pill('< $pertama Buku',
                          latar: AppColors.subtle,
                          warnaTeks: AppColors.textMuted),
                      const SizedBox(height: 8),
                      const Text('Belum Mendapat Bonus',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                      Text('Tambah buku hingga minimal $pertama eksemplar.',
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Tampilkan satu kartu untuk setiap tier bonus yang tersedia
                for (var i = 0; i < aturan.length; i++) ...[
                  _KartuTier(
                    label: 'TIER ${i + 1}: ${rentang(i)}',
                    nama: aturan[i].name,
                    // Pakai teks promosi bawaan jika tersedia untuk indeks ini
                    keterangan: i < _keterangan.length
                        ? _keterangan[i]
                        : 'Hadiah gratis untuk pembelian ≥ ${aturan[i].minQuantity} buku.',
                    // Tandai tier sedang aktif jika sesuai dengan total buku di keranjang
                    aktif: tierAktif == i + 1 && qty > 0,
                    // Tandai apakah ini tier paling tinggi
                    tertinggi: i == aturan.length - 1,
                  ),
                  const SizedBox(height: 12),
                ],
                // Kotak catatan aturan bahwa bonus tidak digabung
                const InfoBox(
                  jenis: JenisInfo.info,
                  judul: 'Ketentuan Bonus (Tidak Digabung)',
                  pesan:
                      '1. Hanya 1 hadiah tier tertinggi yang berlaku (≥ 5 buku hanya dapat Canvas Tote Bag).\n2. Bonus gratis (Rp 0) dan langsung tercatat otomatis di ringkasan & riwayat pesanan.',
                ),
              ],
            ),
          ),
          // Bagian tombol aksi di bawah layar untuk langsung membuka tab Keranjang
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.textInk,
                ),
                onPressed: () {
                  // Kembali ke halaman awal lalu pindah ke tab Keranjang (indeks 3)
                  final nav = Navigator.of(context);
                  final tab = context.read<TabViewModel>();
                  nav.popUntil((r) => r.isFirst);
                  tab.pilih(3);
                },
                child: const Text('Belanja & Buka Keranjang →'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget kartu untuk menampilkan satu tier bonus merchandise.
class _KartuTier extends StatelessWidget {
  final String label;
  final String nama;
  final String keterangan;
  final bool aktif;
  final bool tertinggi;

  const _KartuTier({
    required this.label,
    required this.nama,
    required this.keterangan,
    required this.aktif,
    required this.tertinggi,
  });

  @override
  Widget build(BuildContext context) {
    // Gunakan warna gelap jika kartu ini adalah tier tertinggi
    final gelap = tertinggi;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: gelap ? AppColors.primary : AppColors.accent50,
        borderRadius: BorderRadius.circular(12),
        // Tebalkan garis tepi jika tier ini sedang aktif
        border: Border.all(
            color: gelap ? AppColors.primary : AppColors.accent200,
            width: aktif ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris label tier dan badge status (AKTIF atau TERTINGGI)
          Row(
            children: [
              Pill(label,
                  latar: AppColors.accent,
                  warnaTeks: AppColors.textInk,
                  ukuranFont: 10),
              const Spacer(),
              // Tampilkan badge AKTIF jika user sudah memenuhi syarat tier ini
              if (aktif)
                const Pill('AKTIF',
                    latar: AppColors.successBg,
                    warnaTeks: AppColors.successText,
                    ukuranFont: 10)
              // Jika belum aktif tapi ini tier tertinggi, tampilkan badge TERTINGGI
              else if (tertinggi)
                const Pill('TERTINGGI',
                    latar: Colors.transparent,
                    warnaTeks: AppColors.accent,
                    ukuranFont: 10),
            ],
          ),
          const SizedBox(height: 8),
          // Nama hadiah merchandise
          Text(nama,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: gelap ? Colors.white : AppColors.textInk)),
          const SizedBox(height: 2),
          // Deskripsi singkat hadiah merchandise
          Text(keterangan,
              style: TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  color: gelap ? Colors.white70 : AppColors.textBody)),
        ],
      ),
    );
  }
}

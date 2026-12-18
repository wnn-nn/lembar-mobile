import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../viewmodels/tab_viewmodel.dart';
import '../login_view.dart';
import '../register_view.dart';
import 'common_widgets.dart';

/// Ditampilkan di tab Favorit / Keranjang / Profil untuk Tamu (belum login).
class LoginRequiredView extends StatelessWidget {
  final String judul;
  final String keterangan;
  final List<String> manfaat;

  const LoginRequiredView({
    super.key,
    this.judul = 'Fitur Khusus Pengguna',
    required this.keterangan,
    this.manfaat = const [
      'Simpan novel favorit lintas perangkat',
      'Checkout simulasi & riwayat pesanan',
      'Bonus Bookmark & Canvas Tote Bag',
    ],
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon gembok bulat penanda fitur memerlukan login
            const IkonBulat(Icons.lock_outline_rounded, ukuran: 96),
            const SizedBox(height: 18),
            // Judul halaman ajakan masuk
            Text(judul,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            // Keterangan alasan perlu login untuk fitur ini
            Text(keterangan,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, height: 1.45)),
            const SizedBox(height: 18),
            // Kartu daftar manfaat jika masuk sebagai Pengguna
            KartuPutih(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tampilkan setiap poin manfaat; poin terakhir disorot warna emas
                  for (var i = 0; i < manfaat.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        manfaat[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: i == manfaat.length - 1
                              ? AppColors.accent700
                              : AppColors.textInk,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Tombol untuk menuju halaman login
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginView()),
              ),
              child: const Text('Masuk ke Akun Lembar'),
            ),
            const SizedBox(height: 10),
            // Tombol untuk menuju halaman pendaftaran akun baru
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterView()),
              ),
              child: const Text('Daftar Akun Pengguna Baru'),
            ),
            const SizedBox(height: 8),
            // Tombol untuk kembali melihat Katalog dalam Mode Tamu (tab indeks 1)
            TextButton(
              onPressed: () => context.read<TabViewModel>().pilih(1),
              child: const Text('← Kembali Lihat Katalog sebagai Tamu'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'login_view.dart';
import 'widgets/common_widgets.dart';
import 'widgets/lembar_logo.dart';

/// Layar sambutan (M01): masuk / daftar atau jelajahi sebagai Tamu.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Column(
        children: [
          // Bagian atas berisi lingkaran emblem, logo, dan nama aplikasi Lembar
          Expanded(
            child: Center(
              child: Container(
                width: 210,
                height: 210,
                decoration: const BoxDecoration(
                  color: AppColors.primary600,
                  shape: BoxShape.circle,
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LembarMark(tinggi: 84, warnaTegak: Colors.white),
                    SizedBox(height: 10),
                    Text('Lembar',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 6),
                    Text('TOKO BUKU FIKSI DIGITAL',
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 9,
                            letterSpacing: 1.2)),
                  ],
                ),
              ),
            ),
          ),
          // Kartu putih di bagian bawah berisi ajakan dan tombol masuk/tamu
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Lencana info promo bonus merchandise
                  const Pill('BONUS MERCHANDISE',
                      latar: AppColors.accent100,
                      warnaTeks: AppColors.accent700,
                      ukuranFont: 10),
                  const SizedBox(height: 12),
                  // Slogan sambutan aplikasi
                  const Text('Setiap lembar bawa',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const Text('petualangan baru.',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                  const SizedBox(height: 8),
                  // Penjelasan singkat fitur aplikasi
                  const Text(
                    'Jelajahi 50+ novel fiksi pilihan, simpan Favorit, & kumpulkan gratis Bookmark atau Tote Bag!',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  // Tombol untuk menuju halaman login/daftar akun
                  FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginView()),
                    ),
                    child: const Text('Masuk / Daftar Pengguna'),
                  ),
                  const SizedBox(height: 8),
                  // Tombol untuk langsung menjelajah aplikasi tanpa login (Mode Tamu)
                  OutlinedButton(
                    onPressed: () =>
                        context.read<AuthViewModel>().masukSebagaiTamu(),
                    child: const Text('Jelajahi sebagai Tamu →'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

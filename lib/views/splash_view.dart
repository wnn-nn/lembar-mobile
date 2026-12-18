import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'main_shell_view.dart';
import 'welcome_view.dart';
import 'widgets/lembar_logo.dart';
import 'widgets/session_helper.dart';

/// Layar pembuka: membaca sesi login tersimpan.
/// - sudah login atau memilih Tamu -> kerangka utama
/// - selain itu -> layar sambutan (Welcome)
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    // Jalankan pemulihan sesi setelah frame pertama selesai digambar
    WidgetsBinding.instance.addPostFrameCallback((_) => _mulai());
  }

  // Cek apakah ada sesi login yang tersimpan di penyimpanan HP
  Future<void> _mulai() async {
    final auth = context.read<AuthViewModel>();
    await auth.pulihkanSesi();
    if (!mounted) return;
    // Jika sesi login valid, langsung muat favorit, keranjang, dan riwayat pesanan
    if (auth.sudahLogin) sinkronkanSetelahLogin(context);
  }

  @override
  Widget build(BuildContext context) {
    // Pantau status kesiapan dan login dari AuthViewModel
    final auth = context.watch<AuthViewModel>();

    // Selama sesi masih diperiksa, tampilkan layar splash dengan logo Lembar
    if (!auth.sudahSiap) {
      return const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(child: LembarWordmark(tinggi: 44, terbalik: true)),
      );
    }
    // Jika sudah login atau masuk sebagai Tamu, tampilkan kerangka utama aplikasi
    if (auth.sudahLogin || auth.modeTamu) return const MainShellView();
    // Jika belum login dan belum memilih mode, tampilkan layar sambutan
    return const WelcomeView();
  }
}

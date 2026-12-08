import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/favorite_viewmodel.dart';
import '../viewmodels/order_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'bonus_info_view.dart';
import 'edit_profile_view.dart';
import 'orders_view.dart';
import 'widgets/login_required_view.dart';
import 'widgets/session_helper.dart';

/// Profil Saya (M10), dialog logout (M19), dan Mode Tamu.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  Future<void> _keluar(BuildContext context) async {
    final user = context.read<AuthViewModel>().user;
    final yakin = await tampilkanKonfirmasi(
      context,
      ikon: Icons.logout,
      judul: 'Keluar dari Lembar?',
      pesan:
          'Sesi ${user?.name ?? 'kamu'} akan dihapus dari perangkat ini. Favorit & Keranjang tetap tersimpan di akunmu.',
      teksYa: 'Ya, Logout',
    );
    if (!yakin || !context.mounted) return;

    final auth = context.read<AuthViewModel>();
    final tab = context.read<TabViewModel>();
    bersihkanSetelahLogout(context);
    await auth.logout();
    tab.pilih(0);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: const Text('Profil Saya',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ),
        body: const LoginRequiredView(
          keterangan:
              'Masuk atau daftar akun Pengguna untuk melihat profil dan riwayat pesananmu.',
        ),
      );
    }

    final jumlahFavorit = context.watch<FavoriteViewModel>().daftar.length;
    final jumlahKeranjang = context.watch<CartViewModel>().totalQuantity;
    final jumlahPesanan = context.watch<OrderViewModel>().daftar.length;

    Widget statistik(String angka, String label, {bool emas = false}) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(angka,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: emas ? AppColors.accent600 : AppColors.primary)),
                Text(label,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ),
        );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Kepala burgundy
            Container(
              width: double.infinity,
              color: AppColors.primary,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                  child: Column(
                    children: [
                      const Text('Profil Saya',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      CircleAvatar(
                        radius: 38,
                        backgroundColor: AppColors.accent,
                        child: Text(user.inisial,
                            style: const TextStyle(
                                fontSize: 28,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 10),
                      Text(user.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800)),
                      Text(user.email,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        statistik('$jumlahFavorit', 'Favorit'),
                        const SizedBox(width: 10),
                        statistik('$jumlahKeranjang', 'Keranjang'),
                        const SizedBox(width: 10),
                        statistik('$jumlahPesanan', 'Pesanan', emas: true),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _menu(
                            'Kelola Profil Pengguna',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const EditProfileView()),
                            ),
                          ),
                          const Divider(height: 1),
                          _menu(
                            'Riwayat Pesanan Simulasi',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const OrdersView()),
                            ),
                          ),
                          const Divider(height: 1),
                          _menu(
                            'Info Bonus Merchandise',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const BonusInfoView()),
                            ),
                          ),
                          const Divider(height: 1),
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Text('Status Akun: ',
                                    style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12)),
                                Text('Pengguna Aktif',
                                    style: TextStyle(
                                        color: AppColors.successText,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => _keluar(context),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.errorBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3)),
                        ),
                        child: const Text('Logout / Keluar Akun',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: AppColors.errorText,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menu(String judul, VoidCallback onTap) {
    return ListTile(
      title: Text(judul,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/favorite_viewmodel.dart';
import '../../viewmodels/order_viewmodel.dart';
import '../login_view.dart';
import 'common_widgets.dart';

/// Memuat data milik pengguna (favorit, keranjang, pesanan) setelah login.
void sinkronkanSetelahLogin(BuildContext context) {
  context.read<FavoriteViewModel>().muat();
  context.read<CartViewModel>().muat();
  context.read<OrderViewModel>().muat();
}

/// Mengosongkan data milik pengguna setelah logout.
void bersihkanSetelahLogout(BuildContext context) {
  context.read<FavoriteViewModel>().bersihkan();
  context.read<CartViewModel>().bersihkan();
  context.read<OrderViewModel>().bersihkan();
}

/// Mengecek apakah pengguna sudah login. Tamu hanya boleh melihat dan
/// mencari buku, jadi aksi lain menampilkan dialog "Masuk untuk Melanjutkan".
/// Mengembalikan true kalau sudah login.
bool pastikanLogin(BuildContext context, {String? pesan}) {
  if (context.read<AuthViewModel>().sudahLogin) return true;

  final navigator = Navigator.of(context);
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const IkonBulat(Icons.lock_outline_rounded),
            const SizedBox(height: 14),
            const Text('Masuk untuk Melanjutkan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              pesan ??
                  'Mode Tamu hanya bisa melihat & mencari buku. Masuk akun Pengguna untuk simpan Favorit & tambah buku ke Keranjang!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                navigator.push(
                  MaterialPageRoute(builder: (_) => const LoginView()),
                );
              },
              child: const Text('Masuk / Daftar Pengguna'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Nanti Saja, Lanjut Tamu'),
            ),
          ],
        ),
      ),
    ),
  );
  return false;
}

/// Dialog konfirmasi (logout, hapus dari keranjang). Mengembalikan true kalau "Ya".
Future<bool> tampilkanKonfirmasi(
  BuildContext context, {
  required IconData ikon,
  required String judul,
  required String pesan,
  Widget? isi,
  String teksYa = 'Ya',
  String teksBatal = 'Batal',
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IkonBulat(ikon,
                warnaIkon: AppColors.error, latar: AppColors.errorBg),
            const SizedBox(height: 14),
            Text(judul,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            if (pesan.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(pesan,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textMuted, height: 1.4)),
            ],
            if (isi != null) ...[const SizedBox(height: 14), isi],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(teksBatal),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.error),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(teksYa),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return hasil ?? false;
}

/// Toast mengambang (sukses / peringatan / error / info) sesuai desain.
void _toast(BuildContext context, String pesan, Color latar, Color teks,
    IconData ikon) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: latar,
      elevation: 0,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: teks.withValues(alpha: 0.3)),
      ),
      content: Row(
        children: [
          Icon(ikon, color: teks, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(pesan,
                style: TextStyle(
                    color: teks, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ],
      ),
    ),
  );
}

void tampilkanSukses(BuildContext c, String pesan) => _toast(c, pesan,
    AppColors.successBg, AppColors.successText, Icons.check_circle_outline);

void tampilkanPeringatan(BuildContext c, String pesan) => _toast(c, pesan,
    AppColors.warningBg, AppColors.warningText, Icons.warning_amber_rounded);

void tampilkanError(BuildContext c, String pesan) => _toast(
    c, pesan, AppColors.errorBg, AppColors.errorText, Icons.error_outline);

void tampilkanInfo(BuildContext c, String pesan) =>
    _toast(c, pesan, AppColors.infoBg, AppColors.infoText, Icons.info_outline);

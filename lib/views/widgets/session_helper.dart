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
  // Muat daftar buku favorit, isi keranjang, dan riwayat pesanan dari server
  context.read<FavoriteViewModel>().muat();
  context.read<CartViewModel>().muat();
  context.read<OrderViewModel>().muat();
}

/// Mengosongkan data milik pengguna setelah logout.
void bersihkanSetelahLogout(BuildContext context) {
  // Hapus data favorit, keranjang, dan pesanan dari state lokal saat keluar akun
  context.read<FavoriteViewModel>().bersihkan();
  context.read<CartViewModel>().bersihkan();
  context.read<OrderViewModel>().bersihkan();
}

/// Mengecek apakah pengguna sudah login. Tamu hanya boleh melihat dan
/// mencari buku, jadi aksi lain menampilkan dialog "Masuk untuk Melanjutkan".
/// Mengembalikan true kalau sudah login.
bool pastikanLogin(BuildContext context, {String? pesan}) {
  // Jika pengguna sudah login, langsung izinkan aksi dilanjutkan
  if (context.read<AuthViewModel>().sudahLogin) return true;

  // Simpan Navigator sebelum dialog tampil agar aman dipakai saat tombol diklik
  final navigator = Navigator.of(context);
  // Tampilkan dialog ajakan login untuk pengguna Mode Tamu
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
            // Tampilkan pesan khusus jika ada, atau pesan bawaan Mode Tamu
            Text(
              pesan ??
                  'Mode Tamu hanya bisa melihat & mencari buku. Masuk akun Pengguna untuk simpan Favorit & tambah buku ke Keranjang!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 18),
            // Tombol tutup dialog lalu buka halaman Login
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
            // Tombol tutup dialog untuk tetap menjelajah sebagai Tamu
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Nanti Saja, Lanjut Tamu'),
            ),
          ],
        ),
      ),
    ),
  );
  // Kembalikan false karena pengguna belum login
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
  // Tampilkan dialog konfirmasi dan tunggu pilihan pengguna (true/false)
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
            // Ikon lingkaran berwarna merah di bagian atas dialog
            IkonBulat(ikon,
                warnaIkon: AppColors.error, latar: AppColors.errorBg),
            const SizedBox(height: 14),
            Text(judul,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            // Tampilkan teks pesan jika tidak kosong
            if (pesan.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(pesan,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textMuted, height: 1.4)),
            ],
            // Tampilkan widget isi tambahan jika disediakan (misalnya ringkasan item)
            if (isi != null) ...[const SizedBox(height: 14), isi],
            const SizedBox(height: 18),
            // Baris berisi tombol Batal dan tombol Ya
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
  // Jika dialog ditutup paksa dari luar, anggap pengguna membatalkan (false)
  return hasil ?? false;
}

/// Toast mengambang (sukses / peringatan / error / info) sesuai desain.
void _toast(BuildContext context, String pesan, Color latar, Color teks,
    IconData ikon) {
  // Sembunyikan toast sebelumnya agar tidak menumpuk lalu tampilkan toast baru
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

// Shortcut untuk menampilkan toast sukses berwarna hijau
void tampilkanSukses(BuildContext c, String pesan) => _toast(c, pesan,
    AppColors.successBg, AppColors.successText, Icons.check_circle_outline);

// Shortcut untuk menampilkan toast peringatan berwarna kuning
void tampilkanPeringatan(BuildContext c, String pesan) => _toast(c, pesan,
    AppColors.warningBg, AppColors.warningText, Icons.warning_amber_rounded);

// Shortcut untuk menampilkan toast error berwarna merah
void tampilkanError(BuildContext c, String pesan) => _toast(
    c, pesan, AppColors.errorBg, AppColors.errorText, Icons.error_outline);

// Shortcut untuk menampilkan toast informasi berwarna biru
void tampilkanInfo(BuildContext c, String pesan) =>
    _toast(c, pesan, AppColors.infoBg, AppColors.infoText, Icons.info_outline);

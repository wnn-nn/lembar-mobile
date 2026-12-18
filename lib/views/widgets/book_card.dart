import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../models/book_model.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/favorite_viewmodel.dart';
import '../book_detail_view.dart';
import 'book_cover.dart';
import 'common_widgets.dart';
import 'session_helper.dart';

/// Tombol hati (favorit). [kotak] = bentuk persegi (di bar bawah halaman detail),
/// kalau tidak, bulat putih (di atas cover).
class FavoriteButton extends StatelessWidget {
  final BookModel buku;
  final bool kotak;

  const FavoriteButton({super.key, required this.buku, this.kotak = false});

  @override
  Widget build(BuildContext context) {
    // Cek apakah buku ini sudah masuk daftar favorit pengguna
    final favorit = context.watch<FavoriteViewModel>().isFavorit(buku.id);

    // Pilih ikon hati penuh jika favorit, atau garis luar jika belum
    final ikon = Icon(
      favorit ? Icons.favorite : Icons.favorite_border,
      size: kotak ? 22 : 18,
      color: AppColors.primary,
    );

    return GestureDetector(
      onTap: () async {
        // Pastikan pengguna sudah login sebelum menyimpan atau menghapus favorit
        if (!pastikanLogin(context)) return;
        // Ubah status favorit buku ke server
        final error = await context.read<FavoriteViewModel>().toggle(buku);
        if (!context.mounted) return;
        // Tampilkan pesan error jika gagal, atau toast sukses jika baru ditambahkan
        if (error != null) {
          tampilkanError(context, error);
        } else if (!favorit) {
          tampilkanSukses(context, '"${buku.title}" disimpan ke Favorit');
        }
      },
      child: Container(
        width: kotak ? 48 : 30,
        height: kotak ? 48 : 30,
        decoration: BoxDecoration(
          color: kotak ? AppColors.primary50 : Colors.white,
          shape: kotak ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: kotak ? BorderRadius.circular(8) : null,
          border: kotak ? Border.all(color: AppColors.primary200) : null,
        ),
        child: ikon,
      ),
    );
  }
}

/// Menambah buku ke keranjang (dipakai kartu buku, detail, dan favorit).
Future<void> tambahKeKeranjang(BuildContext context, BookModel buku) async {
  // Pastikan pengguna sudah login sebelum menambah ke keranjang
  if (!pastikanLogin(context)) return;
  // Tambahkan 1 eksemplar buku ke keranjang melalui CartViewModel
  final cart = context.read<CartViewModel>();
  final error = await cart.tambah(buku, 1);
  if (!context.mounted) return;
  // Jika gagal, tampilkan toast error
  if (error != null) {
    tampilkanError(context, error);
    return;
  }
  // Tampilkan notifikasi sukses ditambahkan ke keranjang
  tampilkanSukses(context, '"${buku.title}" ditambahkan ke Keranjang');
  // Jika sisa stok buku tinggal 3 atau kurang, tampilkan peringatan stok menipis
  if (buku.stock <= 3) {
    // Tunda sebentar agar toast peringatan muncul setelah toast sukses
    Future.delayed(const Duration(milliseconds: 600), () {
      if (context.mounted) {
        tampilkanPeringatan(
            context, 'Stok buku "${buku.title}" tersisa ${buku.stock} eksemplar lagi');
      }
    });
  }
}

/// Kartu buku untuk grid Beranda dan Katalog.
class BookCard extends StatelessWidget {
  final BookModel buku;

  const BookCard({super.key, required this.buku});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Buka halaman detail buku saat kartu diketuk
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookDetailView(buku: buku)),
      ),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian cover buku dengan tombol favorit di pojok kanan atas
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: BookCover(
                      url: buku.coverUrl,
                      judul: buku.title,
                      penulis: buku.author,
                      habis: buku.habis,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: FavoriteButton(buku: buku),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Label genre buku jika ada
            if (buku.genre.isNotEmpty)
              Pill(buku.genre, ukuranFont: 9.5),
            const SizedBox(height: 4),
            // Judul buku maksimal 1 baris
            Text(
              buku.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: buku.habis ? AppColors.textMuted : AppColors.textInk,
              ),
            ),
            // Nama penulis maksimal 1 baris
            Text(
              buku.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            const SizedBox(height: 4),
            // Baris harga buku dan badge jumlah stok
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatRupiah(buku.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: buku.habis ? AppColors.textMuted : AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                StokBadge(buku.stock),
              ],
            ),
            const SizedBox(height: 8),
            // Tombol cepat "+ Keranjang" (nonaktif jika stok buku habis)
            SizedBox(
              height: 34,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(34),
                  padding: EdgeInsets.zero,
                  textStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700),
                ),
                onPressed:
                    buku.habis ? null : () => tambahKeKeranjang(context, buku),
                child: Text(buku.habis ? 'Stok 0' : '+ Keranjang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

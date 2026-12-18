import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../models/book_model.dart';
import '../services/book_service.dart';
import '../viewmodels/book_detail_viewmodel.dart';
import '../viewmodels/cart_viewmodel.dart';
import 'widgets/book_card.dart';
import 'widgets/book_cover.dart';
import 'widgets/common_widgets.dart';
import 'widgets/state_views.dart';

/// Halaman detail buku (M06) dan versi stok habis (M17).
class BookDetailView extends StatelessWidget {
  final BookModel buku;

  const BookDetailView({super.key, required this.buku});

  @override
  Widget build(BuildContext context) {
    // Sediakan BookDetailViewModel khusus untuk halaman ini lalu langsung muat detail terbaru dari server
    return ChangeNotifierProvider(
      create: (ctx) =>
          BookDetailViewModel(ctx.read<BookService>(), buku.id, awal: buku)
            ..muat(),
      child: const _DetailBody(),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody();

  /// Teks aturan bonus dari data aturan merchandise (atau teks bawaan).
  String _teksBonus(CartViewModel cart) {
    // Ambil daftar aturan bonus dari CartViewModel
    final aturan = cart.aturanMerch;
    // Jika aturan belum tersedia, pakai teks promo default
    if (aturan.isEmpty) return 'Beli ≥ 3 buku gratis Bookmark • ≥ 5 buku Tote Bag';
    // Hapus kata tambahan supaya teks lebih ringkas di kotak info
    String singkat(String nama) => nama.replaceAll(' Eksklusif', '').replaceAll(' Lembar', '');
    final bagian = <String>[];
    // Susun kalimat info untuk tiap tier bonus
    for (var i = 0; i < aturan.length; i++) {
      final a = aturan[i];
      bagian.add(i == 0
          ? 'Beli ≥ ${a.minQuantity} buku gratis ${singkat(a.name)}'
          : '≥ ${a.minQuantity} buku ${singkat(a.name)}');
    }
    // Gabungkan semua tier dengan pemisah titik tengah
    return bagian.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    // Pantau perubahan data detail buku
    final vm = context.watch<BookDetailViewModel>();
    final buku = vm.buku;

    // Jika data buku belum ada, tampilkan layar error atau indikator loading
    if (buku == null) {
      return Scaffold(
        appBar: AppBar(),
        body: vm.pesanError != null
            ? ErrorView(pesan: vm.pesanError!, onCobaLagi: vm.muat)
            : const LoadingView(),
      );
    }

    // Pantau CartViewModel untuk menampilkan informasi promo bonus
    final cart = context.watch<CartViewModel>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Bagian atas: latar krem dengan gambar sampul buku besar, tombol kembali, dan tombol favorit
          Container(
            width: double.infinity,
            color: const Color(0xFFF3ECE4),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 300,
                child: Stack(
                  children: [
                    // Posisikan sampul buku di tengah dengan efek bayangan
                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: BookCover(
                          url: buku.coverUrl,
                          judul: buku.title,
                          penulis: buku.author,
                          lebar: 170,
                          tinggi: 240,
                          habis: buku.habis,
                        ),
                      ),
                    ),
                    // Tombol kembali berbentuk lingkaran putih di kiri atas
                    Positioned(
                      left: 16,
                      top: 8,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_back,
                              size: 20, color: AppColors.primary),
                        ),
                      ),
                    ),
                    // Tombol ikon hati di kanan atas untuk simpan/hapus favorit
                    Positioned(
                      right: 16,
                      top: 8,
                      child: FavoriteButton(buku: buku),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bagian tengah: detail genre, stok, judul, penulis, harga, info bonus, dan sinopsis
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              children: [
                // Baris label genre di kiri dan badge stok di kanan
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (buku.genre.isNotEmpty)
                      Pill(buku.genre,
                          latar: buku.habis
                              ? AppColors.subtle
                              : AppColors.primary50,
                          warnaTeks: buku.habis
                              ? AppColors.textMuted
                              : AppColors.primary)
                    else
                      const SizedBox.shrink(),
                    StokBadge(buku.stock, ukuranFont: 11),
                  ],
                ),
                const SizedBox(height: 10),
                // Judul buku (warna meredup jika stok habis)
                Text(buku.title,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color:
                            buku.habis ? AppColors.textMuted : AppColors.textInk)),
                const SizedBox(height: 2),
                // Nama penulis dan kategori buku (jika ada)
                Text(
                  'Oleh ${buku.author}${buku.category.isNotEmpty ? ' • ${buku.category}' : ''}',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 10),
                // Harga buku dalam format Rupiah
                Text(formatRupiah(buku.price),
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: buku.habis
                            ? AppColors.textMuted
                            : AppColors.primary)),
                const SizedBox(height: 12),
                // Jika stok habis tampilkan info error; jika tersedia tampilkan info promo bonus
                if (buku.habis)
                  const InfoBox(
                    jenis: JenisInfo.error,
                    judul: 'Stok buku ini sedang kosong',
                    pesan: 'Kamu masih bisa menyimpannya ke daftar Favorit.',
                  )
                else
                  InfoBox(
                    jenis: JenisInfo.emas,
                    pesan: _teksBonus(cart),
                    ikon: Icons.card_giftcard,
                  ),
                // Tampilkan sinopsis hanya jika stok buku masih tersedia
                if (!buku.habis) ...[
                  const SizedBox(height: 18),
                  const Text('Sinopsis',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    buku.synopsis.isEmpty
                        ? 'Belum ada sinopsis.'
                        : buku.synopsis,
                    style: const TextStyle(
                        height: 1.5,
                        fontSize: 13,
                        color: AppColors.textBody),
                  ),
                ],
              ],
            ),
          ),
          // Bagian bawah tetap: tombol favorit dan tombol tambah ke keranjang
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  // Tombol kotak favorit
                  FavoriteButton(buku: buku, kotak: true),
                  const SizedBox(width: 10),
                  // Tombol tambah ke keranjang (nonaktif otomatis jika stok habis)
                  Expanded(
                    child: FilledButton(
                      onPressed: buku.habis
                          ? null
                          : () => tambahKeKeranjang(context, buku),
                      child: Text(buku.habis
                          ? 'Stok Tidak Tersedia'
                          : '+ Tambah ke Keranjang'),
                    ),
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

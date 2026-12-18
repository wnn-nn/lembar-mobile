import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../models/book_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/favorite_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'book_detail_view.dart';
import 'widgets/book_card.dart';
import 'widgets/book_cover.dart';
import 'widgets/common_widgets.dart';
import 'widgets/login_required_view.dart';
import 'widgets/session_helper.dart';
import 'widgets/state_views.dart';

/// Favorit Saya (M07), kosong (M25), dan Mode Tamu (M23).
class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    // Cek status login dan pantau daftar buku favorit
    final sudahLogin = context.watch<AuthViewModel>().sudahLogin;
    final vm = context.watch<FavoriteViewModel>();

    // Tentukan isi halaman sesuai status login, loading, error, kosong, atau ada data
    Widget isi;
    if (!sudahLogin) {
      // Tampilkan pesan mode tamu dengan tombol masuk/daftar
      isi = const LoginRequiredView(
        keterangan:
            'Kamu sedang masuk sebagai Tamu. Masuk atau daftar akun Pengguna untuk mengakses Favorit, Keranjang, & Profil.',
      );
    } else if (vm.isLoading && vm.daftar.isEmpty) {
      // Tampilkan indikator loading saat daftar favorit pertama kali dimuat
      isi = const LoadingView();
    } else if (vm.pesanError != null && vm.daftar.isEmpty) {
      // Tampilkan layar error dengan tombol coba lagi jika gagal memuat favorit
      isi = ErrorView(pesan: vm.pesanError!, onCobaLagi: vm.muat);
    } else if (vm.daftar.isEmpty) {
      // Tampilkan tampilan kosong beserta tombol pintasan ke Katalog atau Beranda
      isi = EmptyView(
        ikon: Icons.favorite_border,
        judul: 'Daftar Favorit Masih Kosong',
        keterangan:
            'Simpan novel fiksi incaranmu dengan mengetuk ikon hati agar mudah ditemukan dan tersinkron otomatis ke Web Lembar.',
        aksi: Column(
          children: [
            FilledButton(
              // Pindah ke tab Katalog (indeks 1)
              onPressed: () => context.read<TabViewModel>().pilih(1),
              child: const Text('Jelajahi Katalog Novel'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              // Pindah ke tab Beranda (indeks 0)
              onPressed: () => context.read<TabViewModel>().pilih(0),
              child: const Text('Lihat Rekomendasi di Beranda'),
            ),
          ],
        ),
      );
    } else {
      // Tampilkan daftar kartu buku favorit yang bisa ditarik untuk refresh
      isi = RefreshIndicator(
        color: AppColors.primary,
        onRefresh: vm.muat,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Tampilkan satu kartu untuk tiap buku favorit
            for (final buku in vm.daftar) ...[
              _KartuFavorit(buku: buku),
              const SizedBox(height: 12),
            ],
            // Catatan kecil bahwa daftar favorit tersinkron dengan versi web
            const KartuPutih(
              warnaGaris: AppColors.border,
              child: Text(
                'Tersinkron otomatis dengan versi Web',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Favorit Saya',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        actions: [
          // Tampilkan jumlah buku favorit atau badge "Mode Tamu" di kanan AppBar
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: sudahLogin
                  ? Pill('${vm.daftar.length} Buku')
                  : const Pill('Mode Tamu',
                      latar: AppColors.accent100,
                      warnaTeks: AppColors.accent700),
            ),
          ),
        ],
      ),
      body: isi,
    );
  }
}

/// Kartu satu item buku di daftar Favorit.
class _KartuFavorit extends StatelessWidget {
  final BookModel buku;

  const _KartuFavorit({required this.buku});

  @override
  Widget build(BuildContext context) {
    // Ketuk kartu untuk membuka halaman detail buku
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookDetailView(buku: buku)),
      ),
      child: KartuPutih(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar sampul buku
            BookCover(
              url: buku.coverUrl,
              judul: buku.title,
              penulis: buku.author,
              lebar: 62,
              tinggi: 86,
              habis: buku.habis,
              tampilLabelHabis: false,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul buku
                  Text(buku.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  // Nama penulis dan info sisa stok jika habis atau tinggal sedikit (<= 3)
                  Text(
                    buku.habis || buku.stock <= 3
                        ? '${buku.author} • ${buku.habis ? 'Stok habis' : 'Sisa Stok: ${buku.stock}'}'
                        : buku.author,
                    style: TextStyle(
                        color: buku.habis
                            ? AppColors.errorText
                            : AppColors.textMuted,
                        fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  // Harga buku
                  Text(formatRupiah(buku.price),
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15)),
                  const SizedBox(height: 8),
                  // Baris tombol pindah ke keranjang dan tombol hapus dari favorit
                  Row(
                    children: [
                      // Tombol masukkan ke keranjang (nonaktif jika stok habis)
                      Expanded(
                        child: SizedBox(
                          height: 34,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(34),
                              padding: EdgeInsets.zero,
                              textStyle: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                            onPressed: buku.habis
                                ? null
                                : () => tambahKeKeranjang(context, buku),
                            child: Text(buku.habis
                                ? 'Stok Habis'
                                : '+ Pindah ke Keranjang'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Tombol ikon hati untuk menghapus buku dari daftar favorit
                      GestureDetector(
                        onTap: () async {
                          final error = await context
                              .read<FavoriteViewModel>()
                              .toggle(buku);
                          if (error != null && context.mounted) {
                            tampilkanError(context, error);
                          }
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.primary50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.favorite,
                              size: 18, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

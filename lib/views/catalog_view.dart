import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/book_model.dart';
import '../viewmodels/book_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'widgets/book_card.dart';
import 'widgets/common_widgets.dart';
import 'widgets/state_views.dart';

/// Katalog Fiksi (M05): pencarian, filter genre, urutan, dan grid buku
/// dengan state kosong (M29), skeleton (M30), dan error (M20).
class CatalogView extends StatefulWidget {
  const CatalogView({super.key});

  @override
  State<CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<CatalogView> {
  // Pengontrol posisi gulir daftar buku untuk pagination
  final ScrollController _scroll = ScrollController();
  // Pengontrol teks kolom pencarian buku
  final TextEditingController _cari = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Dengarkan perubahan posisi scroll untuk memuat halaman buku berikutnya
    _scroll.addListener(() {
      // dekat dasar daftar -> muat halaman berikutnya
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
        context.read<BookViewModel>().muatLagi();
      }
    });
  }

  @override
  void dispose() {
    // Bebaskan controller saat halaman ditutup agar tidak bocor memori
    _scroll.dispose();
    _cari.dispose();
    super.dispose();
  }

  /// Tampilkan panel bottom sheet untuk memilih genre, urutan, dan filter stok.
  Future<void> _bukaFilter() async {
    final vm = context.read<BookViewModel>();
    // Salin nilai filter aktif ke variabel sementara di dalam sheet
    int? genre = vm.genreTerpilih;
    String urutan = vm.urutan;
    bool hanyaStok = vm.hanyaStokTersedia;

    // Buka bottom sheet dan tunggu hasil apakah pengguna menekan "Terapkan Filter"
    final terapkan = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          // Helper untuk membuat tombol pill/chip pilihan genre
          Widget chip(String label, bool aktif, VoidCallback onTap) =>
              GestureDetector(
                onTap: () => setSheet(onTap),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: aktif ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                        color:
                            aktif ? AppColors.primary : AppColors.borderStrong),
                  ),
                  child: Text(label,
                      style: TextStyle(
                          color: aktif ? Colors.white : AppColors.textBody,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
              );

          // Helper untuk membuat judul seksi di dalam bottom sheet
          Widget judulBagian(String teks) => Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: Text(teks,
                    style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6)),
              );

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Garis pegangan kecil di bagian atas bottom sheet
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderStrong,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Judul panel dan tombol Reset ke pengaturan awal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Filter & Urutkan',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800)),
                        TextButton(
                          onPressed: () => setSheet(() {
                            genre = null;
                            urutan = 'newest';
                            hanyaStok = false;
                          }),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    // Pilihan genre buku
                    judulBagian('GENRE BUKU FIKSI'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        chip('Semua', genre == null, () => genre = null),
                        for (final g in vm.daftarGenre)
                          chip(g.name, genre == g.id, () => genre = g.id),
                      ],
                    ),
                    // Pilihan urutan tampilan buku
                    judulBagian('URUTKAN BERDASARKAN'),
                    for (final e in BookViewModel.pilihanUrutan.entries)
                      GestureDetector(
                        onTap: () => setSheet(() => urutan = e.key),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: urutan == e.key
                                ? AppColors.primary50
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: urutan == e.key
                                    ? AppColors.primary
                                    : AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(e.value,
                                    style: TextStyle(
                                        fontWeight: urutan == e.key
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: urutan == e.key
                                            ? AppColors.primary
                                            : AppColors.textBody)),
                              ),
                              Icon(
                                urutan == e.key
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                color: urutan == e.key
                                    ? AppColors.primary
                                    : AppColors.borderStrong,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    // Kotak centang untuk menyaring hanya buku yang stoknya masih ada
                    GestureDetector(
                      onTap: () => setSheet(() => hanyaStok = !hanyaStok),
                      child: Row(
                        children: [
                          Icon(
                            hanyaStok
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: hanyaStok
                                ? AppColors.primary
                                : AppColors.borderStrong,
                          ),
                          const SizedBox(width: 8),
                          const Text('Hanya tampilkan buku stok tersedia',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Tombol untuk menerapkan filter terpilih dan menutup bottom sheet
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Terapkan Filter'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    // Jika pengguna menekan Terapkan Filter, perbarui filter di BookViewModel
    if (terapkan == true && mounted) {
      vm.terapkanFilter(genreId: genre, urutanBaru: urutan, hanyaStok: hanyaStok);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pantau daftar buku dan status tab aktif
    final vm = context.watch<BookViewModel>();
    final tab = context.watch<TabViewModel>();

    // Tombol filter di Beranda meminta panel filter langsung terbuka
    if (tab.bukaFilter && tab.indexAktif == 1) {
      tab.filterSudahDibuka();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _bukaFilter();
      });
    }

    // sinkronkan kolom cari bila kata kunci diubah dari tempat lain (mis. Beranda)
    if (_cari.text != vm.kataKunci) {
      _cari.value = TextEditingValue(
        text: vm.kataKunci,
        selection: TextSelection.collapsed(offset: vm.kataKunci.length),
      );
    }

    // Ambil daftar buku yang tampil setelah filter lokal (misalnya hanya stok tersedia)
    final tampil = vm.bukuKatalogTampil;
    // Ambil nama genre yang sedang dipilih (jika ada)
    final namaGenre = vm.namaGenre(vm.genreTerpilih);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Katalog Fiksi',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        actions: [
          // Tampilkan jumlah total buku di kanan AppBar
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text('${vm.totalBuku} buku',
                  style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Kolom pencarian judul atau penulis buku
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: TextField(
              controller: _cari,
              onChanged: vm.ubahKataKunci,
              onSubmitted: vm.cariSekarang,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari judul, penulis...',
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.textMuted),
                // Tampilkan tombol silang untuk menghapus kata kunci saat kolom tidak kosong
                suffixIcon: vm.kataKunci.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.cancel,
                            color: AppColors.borderStrong, size: 20),
                        onPressed: () => vm.cariSekarang(''),
                      ),
              ),
            ),
          ),
          // Baris tombol Filter dan tombol Urutan di bawah kolom pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                // Tombol untuk membuka panel filter
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(38)),
                    onPressed: _bukaFilter,
                    icon: const Icon(Icons.tune, size: 16),
                    label: Text(vm.jumlahFilterAktif > 0
                        ? 'Filter (${vm.jumlahFilterAktif})'
                        : 'Filter'),
                  ),
                ),
                const SizedBox(width: 10),
                // Tombol ringkas yang menampilkan urutan aktif dan membuka panel filter
                Expanded(
                  flex: 3,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(38)),
                    onPressed: _bukaFilter,
                    child: Text(
                      'Urutan: ${BookViewModel.pilihanUrutan[vm.urutan]} ▾',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Tampilkan ringkasan hasil pencarian/filter jika sedang aktif dan tidak loading
          if (vm.adaPencarianAtauFilter && !vm.isLoadingKatalog)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
                children: [
                  if (namaGenre != null) ...[
                    Pill(namaGenre, ukuranFont: 11),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      vm.kataKunci.trim().isEmpty
                          ? '${tampil.length} buku ditemukan'
                          : 'Menampilkan ${tampil.length} hasil untuk "${vm.kataKunci.trim()}"',
                      textAlign:
                          namaGenre != null ? TextAlign.right : TextAlign.left,
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          // Area utama untuk menampilkan grid buku, loading skeleton, kosong, atau error
          Expanded(child: _isi(vm, tampil, namaGenre)),
        ],
      ),
    );
  }

  /// Pilih tampilan isi katalog sesuai kondisi loading, error, kosong, atau ada data.
  Widget _isi(BookViewModel vm, List<BookModel> tampil, String? namaGenre) {
    // Tampilkan placeholder skeleton saat memuat katalog pertama kali
    if (vm.isLoadingKatalog && vm.bukuKatalog.isEmpty) {
      return const SkeletonGrid();
    }
    // Tampilkan layar error jika gagal mengambil data katalog
    if (vm.errorKatalog != null && vm.bukuKatalog.isEmpty) {
      return ErrorView(
        judul: 'Gagal Memuat Data Katalog',
        pesan:
            'Koneksi ke server Lembar terputus. Periksa jaringan internetmu lalu coba lagi.',
        onCobaLagi: vm.muatKatalog,
      );
    }
    // Tampilkan layar kosong beserta tombol reset dan saran pencarian jika tidak ada hasil
    if (tampil.isEmpty) {
      final kata = vm.kataKunci.trim();
      final keterangan = kata.isNotEmpty
          ? 'Tidak ada hasil untuk "$kata"${namaGenre != null ? ' pada filter genre $namaGenre' : ''}. Coba kata kunci judul, penulis, atau genre lainnya.'
          : 'Belum ada buku yang cocok dengan filter ini.';
      return EmptyView(
        ikon: Icons.search,
        judul: 'Novel Tidak Ditemukan',
        keterangan: keterangan,
        aksi: Column(
          children: [
            FilledButton(
              onPressed: vm.resetPencarianDanFilter,
              child: const Text('Reset Pencarian & Filter'),
            ),
            const SizedBox(height: 14),
            const Text('Coba Pencarian Populer:',
                style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            // Chip saran kata kunci populer yang bisa langsung diklik
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final saran in ['Laut Bercerita', 'Tere Liye', 'Misteri'])
                  GestureDetector(
                    onTap: () => vm.cariSekarang(saran),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderStrong),
                      ),
                      child: Text(saran,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    // Tampilkan grid 2 kolom buku yang bisa ditarik ke bawah untuk memuat ulang
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: vm.muatKatalog,
      child: GridView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.5,
        ),
        // Tambahkan 1 slot loading di akhir grid jika sedang memuat halaman berikutnya
        itemCount: tampil.length + (vm.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= tampil.length) return const LoadingView();
          return BookCard(buku: tampil[index]);
        },
      ),
    );
  }
}

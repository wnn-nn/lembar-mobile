import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/book_viewmodel.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'bonus_info_view.dart';
import 'login_view.dart';
import 'widgets/bonus_tracker.dart';
import 'widgets/book_card.dart';
import 'widgets/lembar_logo.dart';
import 'widgets/state_views.dart';

/// Beranda (M04): sapaan, pencarian, pelacak bonus, genre, dan buku populer.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // Pantau data buku, status login, dan isi keranjang
    final vm = context.watch<BookViewModel>();
    final auth = context.watch<AuthViewModel>();
    final cart = context.watch<CartViewModel>();
    final user = auth.user;
    // Ambil status pelacak bonus hanya jika pengguna sudah login dan keranjang ada isinya
    final bonus = auth.sudahLogin && cart.items.isNotEmpty ? cart.bonus : null;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        // Tarik ke bawah untuk menyegarkan daftar buku di Beranda
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: vm.muatBeranda,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              // Header: logo + keranjang + avatar
              Row(
                children: [
                  const LembarWordmark(tinggi: 26),
                  const Spacer(),
                  // Jika sudah login, tampilkan pill jumlah keranjang dan avatar inisial
                  if (user != null) ...[
                    // Ketuk pill jumlah untuk langsung pindah ke tab Keranjang (indeks 3)
                    GestureDetector(
                      onTap: () => context.read<TabViewModel>().pilih(3),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent100,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.accent200),
                        ),
                        child: Text('${cart.totalQuantity}',
                            style: const TextStyle(
                                color: AppColors.accent700,
                                fontWeight: FontWeight.w800,
                                fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Ketuk avatar untuk langsung pindah ke tab Profil (indeks 4)
                    GestureDetector(
                      onTap: () => context.read<TabViewModel>().pilih(4),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primary,
                        child: Text(user.inisial,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ] else
                    // Jika masih mode Tamu, tampilkan tombol "Masuk" untuk membuka LoginView
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginView()),
                      ),
                      child: const Text('Masuk'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              // Teks sapaan sesuai nama pengguna atau "Halo, Tamu"
              Text(
                user == null ? 'Halo, Tamu' : 'Halo, ${user.name}',
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 2),
              const Text('Mau baca novel apa hari ini?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),

              // Pencarian + tombol filter
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      textInputAction: TextInputAction.search,
                      // Saat pengguna menekan Enter/Cari, jalankan pencarian dan buka tab Katalog
                      onSubmitted: (teks) {
                        context.read<BookViewModel>().cariSekarang(teks);
                        context.read<TabViewModel>().pilih(1);
                      },
                      decoration: const InputDecoration(
                        hintText: 'Cari judul, penulis...',
                        prefixIcon:
                            Icon(Icons.search, color: AppColors.textMuted),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Tombol ikon filter yang memindahkan ke tab Katalog sekaligus membuka panel filter
                  GestureDetector(
                    onTap: () =>
                        context.read<TabViewModel>().bukaFilterDiKatalog(),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.tune, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Pelacak bonus (kalau keranjang berisi) atau banner promo
              if (bonus != null)
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BonusInfoView()),
                  ),
                  child: BonusTracker(status: bonus, gelap: true),
                )
              else
                // Banner promo informasi hadiah merchandise saat keranjang masih kosong/belum login
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BonusInfoView()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kumpulkan Buku, Raih Hadiah!',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14)),
                              SizedBox(height: 4),
                              Text(
                                  'Beli ≥ 3 buku gratis Bookmark, ≥ 5 buku Canvas Tote Bag.',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.card_giftcard,
                            color: AppColors.accent, size: 34),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 14),

              // Daftar chip genre yang bisa digeser ke samping untuk menyaring buku di Beranda
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _ChipGenre('Semua', vm.genreBeranda == null,
                        () => vm.pilihGenreBeranda(null)),
                    for (final g in vm.daftarGenre)
                      _ChipGenre(g.name, vm.genreBeranda == g.id,
                          () => vm.pilihGenreBeranda(g.id)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Judul seksi buku populer dan tombol "Lihat Semua" ke tab Katalog
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Pilihan Fiksi Populer',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  TextButton(
                    onPressed: () {
                      context.read<BookViewModel>().bukaKatalogDariBeranda();
                      context.read<TabViewModel>().pilih(1);
                    },
                    child: const Text('Lihat Semua →'),
                  ),
                ],
              ),
              // Isi daftar buku populer (atau loading/error/kosong)
              _isiBuku(vm),
            ],
          ),
        ),
      ),
    );
  }

  /// Tampilkan grid maksimal 6 buku di Beranda atau status loading/error/kosong.
  Widget _isiBuku(BookViewModel vm) {
    // Tampilkan indikator loading saat data beranda pertama kali dimuat
    if (vm.isLoadingBeranda && vm.bukuBeranda.isEmpty) {
      return const SizedBox(height: 260, child: LoadingView());
    }
    // Tampilkan layar error dengan tombol coba lagi jika gagal memuat data
    if (vm.errorBeranda != null && vm.bukuBeranda.isEmpty) {
      return SizedBox(
        height: 320,
        child: ErrorView(
          judul: 'Gagal Memuat Data Katalog',
          pesan: vm.errorBeranda!,
          onCobaLagi: vm.muatBeranda,
        ),
      );
    }
    // Tampilkan pesan kosong jika genre terpilih belum memiliki buku
    if (vm.bukuBeranda.isEmpty) {
      return const SizedBox(
        height: 220,
        child: EmptyView(
          ikon: Icons.menu_book_outlined,
          judul: 'Belum ada buku',
          keterangan: 'Coba pilih genre lain.',
        ),
      );
    }
    // Batasi maksimal 6 buku yang tampil di Beranda
    final tampil = vm.bukuBeranda.take(6).toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.5,
      ),
      itemCount: tampil.length,
      itemBuilder: (context, index) => BookCard(buku: tampil[index]),
    );
  }
}

/// Tombol pill kecil untuk memilih filter genre di halaman Beranda.
class _ChipGenre extends StatelessWidget {
  final String label;
  final bool aktif;
  final VoidCallback onTap;

  const _ChipGenre(this.label, this.aktif, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // Gunakan warna utama jika genre sedang aktif dipilih
            color: aktif ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
                color: aktif ? AppColors.primary : AppColors.borderStrong),
          ),
          child: Text(label,
              style: TextStyle(
                  color: aktif ? Colors.white : AppColors.textBody,
                  fontWeight: FontWeight.w700,
                  fontSize: 12)),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../models/cart_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/favorite_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'bonus_info_view.dart';
import 'checkout_view.dart';
import 'widgets/bonus_tracker.dart';
import 'widgets/book_cover.dart';
import 'widgets/common_widgets.dart';
import 'widgets/login_required_view.dart';
import 'widgets/session_helper.dart';
import 'widgets/state_views.dart';

/// Keranjang (M08): item, stepper jumlah, pelacak bonus, dan tombol checkout.
class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    // Cek status login dan pantau isi keranjang
    final sudahLogin = context.watch<AuthViewModel>().sudahLogin;
    final vm = context.watch<CartViewModel>();

    // Tentukan tampilan isi halaman berdasarkan status login dan data keranjang
    Widget isi;
    if (!sudahLogin) {
      // Tampilkan ajakan login jika pengguna masih mode Tamu
      isi = const LoginRequiredView(
        keterangan:
            'Masuk atau daftar akun Pengguna untuk mengisi Keranjang dan checkout simulasi.',
      );
    } else if (vm.isLoading && vm.items.isEmpty) {
      // Tampilkan indikator loading saat keranjang pertama kali dimuat
      isi = const LoadingView();
    } else if (vm.pesanError != null && vm.items.isEmpty) {
      // Tampilkan layar error dengan tombol coba lagi jika gagal memuat data
      isi = ErrorView(pesan: vm.pesanError!, onCobaLagi: vm.muat);
    } else if (vm.items.isEmpty) {
      // Ambil jumlah buku favorit untuk ditampilkan pada tombol pintasan
      final jumlahFavorit = context.watch<FavoriteViewModel>().daftar.length;
      // Tampilkan tampilan keranjang kosong beserta tombol ke Katalog atau Favorit
      isi = EmptyView(
        ikon: Icons.shopping_cart_outlined,
        judul: 'Keranjangmu Masih Kosong',
        keterangan: 'Yuk pilih novel fiksi favoritmu di katalog!',
        aksi: Column(
          children: [
            const Text('Beli ≥ 3 buku dapat Bookmark gratis',
                style: TextStyle(
                    color: AppColors.accent700,
                    fontWeight: FontWeight.w700,
                    fontSize: 12)),
            const SizedBox(height: 14),
            FilledButton(
              // Pindah ke tab Katalog (indeks 1)
              onPressed: () => context.read<TabViewModel>().pilih(1),
              child: const Text('Jelajahi Katalog Buku'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              // Pindah ke tab Favorit (indeks 2)
              onPressed: () => context.read<TabViewModel>().pilih(2),
              child: Text('Lihat Daftar Favorit ($jumlahFavorit)'),
            ),
          ],
        ),
      );
    } else {
      // Ambil status bonus merchandise saat ini
      final bonus = vm.bonus;
      // Tampilkan pelacak bonus, daftar item keranjang, dan ringkasan di bawah
      isi = Column(
        children: [
          Expanded(
            // Tarik ke bawah untuk menyegarkan isi keranjang
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: vm.muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  // Tampilkan kartu pelacak progres bonus jika data bonus tersedia
                  if (bonus != null) ...[
                    BonusTracker(
                      status: bonus,
                      // Buka halaman detail aturan bonus saat ditekan
                      onAturan: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const BonusInfoView()),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Tampilkan kartu untuk setiap buku di dalam keranjang
                  for (final item in vm.items) ...[
                    _BarisKeranjang(item: item),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
          // Panel ringkasan total harga dan tombol checkout di bagian bawah
          const _Ringkasan(),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Keranjang',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        actions: [
          // Tampilkan total jumlah buku di kanan AppBar jika sudah login dan keranjang tidak kosong
          if (sudahLogin && vm.items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: Text('${vm.totalQuantity} Buku',
                    style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
            ),
        ],
      ),
      body: isi,
    );
  }
}

/// Kartu satu item buku di dalam keranjang belanja.
class _BarisKeranjang extends StatelessWidget {
  final CartItemModel item;

  const _BarisKeranjang({required this.item});

  /// Tampilkan dialog konfirmasi lalu hapus item dari keranjang.
  Future<void> _hapus(BuildContext context) async {
    final vm = context.read<CartViewModel>();
    final buku = item.book;

    // Hitung pengaruh penghapusan terhadap bonus merchandise
    final sisa = vm.totalQuantity - item.quantity;
    final bonusSekarang = vm.namaBonusUntuk(vm.totalQuantity);
    final bonusSesudah = vm.namaBonusUntuk(sisa);
    Widget? pengaruh;
    // Jika penghapusan membuat bonus berubah atau hilang, buat kotak peringatan
    if (bonusSekarang != null && bonusSekarang != bonusSesudah) {
      pengaruh = InfoBox(
        jenis: JenisInfo.peringatan,
        judul: 'Pengaruh ke Bonus Merchandise:',
        pesan:
            'Total buku turun jadi $sisa ($bonusSekarang ${bonusSesudah == null ? 'akan nonaktif' : 'turun ke $bonusSesudah'}).',
      );
    }

    // Minta konfirmasi pengguna sebelum benar-benar menghapus item
    final yakin = await tampilkanKonfirmasi(
      context,
      ikon: Icons.delete_outline,
      judul: 'Hapus dari Keranjang?',
      pesan: '',
      isi: Column(
        children: [
          // Tampilkan ringkasan singkat buku yang akan dihapus
          KartuPutih(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                BookCover(
                  url: buku.coverUrl,
                  judul: buku.title,
                  penulis: buku.author,
                  lebar: 36,
                  tinggi: 50,
                  radius: 4,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(buku.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(
                          '${buku.author} • ${item.quantity} buku • ${formatRupiah(item.subtotal)}',
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tampilkan kotak peringatan bonus jika penghapusan memengaruhi hadiah
          if (pengaruh != null) ...[const SizedBox(height: 10), pengaruh],
        ],
      ),
      teksYa: 'Ya, Hapus',
    );
    // Hentikan proses jika pengguna batal atau halaman sudah tertutup
    if (!yakin || !context.mounted) return;

    // Kirim permintaan hapus item ke server
    final error = await vm.hapus(item);
    if (!context.mounted) return;
    // Tampilkan notifikasi error atau info berhasil
    if (error != null) {
      tampilkanError(context, error);
    } else {
      tampilkanInfo(context, '"${buku.title}" dihapus dari Keranjang');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CartViewModel>();
    final buku = item.book;

    // Fungsi bantu untuk mengubah jumlah item dan menampilkan error jika gagal
    Future<void> ubah(int baru) async {
      final error = await vm.ubahJumlah(item, baru);
      if (error != null && context.mounted) tampilkanError(context, error);
    }

    return KartuPutih(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar sampul buku
          BookCover(
            url: buku.coverUrl,
            judul: buku.title,
            penulis: buku.author,
            lebar: 60,
            tinggi: 84,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Baris judul buku dan tombol ikon tempat sampah untuk hapus
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(buku.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 14)),
                    ),
                    GestureDetector(
                      onTap: vm.isBekerja ? null : () => _hapus(context),
                      child: const Icon(Icons.delete_outline,
                          color: AppColors.error, size: 20),
                    ),
                  ],
                ),
                // Harga satuan buku
                Text('${formatRupiah(buku.price)} / buku',
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(height: 8),
                // Baris tombol pengatur jumlah (- / +) dan subtotal harga item
                Row(
                  children: [
                    _Stepper(
                      jumlah: item.quantity,
                      // Bisa dikurangi jika jumlah lebih dari 1 dan tidak sedang memproses permintaan lain
                      onKurang: item.quantity > 1 && !vm.isBekerja
                          ? () => ubah(item.quantity - 1)
                          : null,
                      // Bisa ditambah jika masih di bawah stok buku dan tidak sedang memproses permintaan lain
                      onTambah: item.quantity < buku.stock && !vm.isBekerja
                          ? () => ubah(item.quantity + 1)
                          : null,
                    ),
                    const Spacer(),
                    Text(formatRupiah(item.subtotal),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol pengatur jumlah (- angka +) pada setiap baris keranjang.
class _Stepper extends StatelessWidget {
  final int jumlah;
  final VoidCallback? onKurang;
  final VoidCallback? onTambah;

  const _Stepper({required this.jumlah, this.onKurang, this.onTambah});

  // Buat satu tombol minus atau plus dengan ukuran tetap
  Widget _tombol(String simbol, VoidCallback? onTap) => GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 30,
          height: 30,
          child: Center(
            child: Text(simbol,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    // Redupkan warna simbol jika tombol sedang nonaktif
                    color: onTap == null
                        ? AppColors.borderStrong
                        : AppColors.textInk)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderStrong),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _tombol('−', onKurang),
          SizedBox(
            width: 26,
            child: Text('$jumlah',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          _tombol('+', onTambah),
        ],
      ),
    );
  }
}

/// Bagian bawah keranjang: bonus, total, dan tombol checkout (emas).
class _Ringkasan extends StatelessWidget {
  const _Ringkasan();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CartViewModel>();
    // Ambil nama bonus merchandise jika total buku memenuhi syarat
    final merch = vm.merchDidapat;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tampilkan baris info bonus gratis jika pengguna mendapat hadiah
            if (merch != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Bonus Merchandise:',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 12)),
                    Text('$merch (Gratis)',
                        style: const TextStyle(
                            color: AppColors.accent700,
                            fontWeight: FontWeight.w800,
                            fontSize: 12)),
                  ],
                ),
              ),
            // Baris total jumlah buku dan total harga belanja
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total (${vm.totalQuantity} Buku)',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                Text(formatRupiah(vm.totalHarga),
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 10),
            // Tombol untuk lanjut ke halaman Checkout Simulasi
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.textInk, // teks gelap di atas emas
              ),
              // Nonaktifkan tombol sementara jika keranjang sedang diperbarui
              onPressed: vm.isBekerja
                  ? null
                  : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CheckoutView()),
                      ),
              child: const Text('Lanjut Checkout Simulasi →'),
            ),
          ],
        ),
      ),
    );
  }
}

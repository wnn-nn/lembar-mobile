import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/book_viewmodel.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/order_viewmodel.dart';
import 'order_success_view.dart';
import 'widgets/book_cover.dart';
import 'widgets/common_widgets.dart';
import 'widgets/session_helper.dart';

/// Checkout Simulasi (M09) dengan penanganan stok berubah (M28).
class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  // Menyimpan pesan error jika proses checkout gagal
  String? _pesanGagal;

  @override
  void initState() {
    super.initState();
    // ambil ulang keranjang supaya stok yang dicek adalah stok terbaru
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CartViewModel>().muat();
    });
  }

  /// Proses konfirmasi pesanan simulasi ke server.
  Future<void> _konfirmasi() async {
    final cart = context.read<CartViewModel>();
    // Bersihkan pesan gagal sebelumnya sebelum mencoba checkout lagi
    setState(() => _pesanGagal = null);

    // Kirim permintaan checkout ke server
    final pesanan = await cart.checkout();
    if (!mounted) return;

    // Jika gagal (misalnya stok berubah), muat ulang keranjang dan tampilkan pesan error
    if (pesanan == null) {
      // stok kemungkinan berubah: segarkan keranjang lalu tampilkan penyesuaian
      final pesan = cart.pesanError ?? 'Checkout gagal. Coba lagi.';
      await cart.muat();
      if (mounted) setState(() => _pesanGagal = pesan);
      return;
    }

    // stok buku berkurang -> segarkan katalog dan riwayat pesanan
    context.read<BookViewModel>().segarkanSemua();
    context.read<OrderViewModel>().muat();

    // Pindah ke halaman sukses pesanan (ganti halaman checkout agar tidak bisa kembali ke sini)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrderSuccessView(pesanan: pesanan)),
    );
  }

  /// Sesuaikan jumlah item di keranjang secara otomatis mengikuti stok terbaru.
  Future<void> _sesuaikan() async {
    final error = await context.read<CartViewModel>().sesuaikanStok();
    if (!mounted) return;
    if (error != null) {
      tampilkanError(context, error);
    } else {
      // Hapus banner error dan beri tahu pengguna bahwa jumlah sudah disesuaikan
      setState(() => _pesanGagal = null);
      tampilkanSukses(context, 'Jumlah buku disesuaikan dengan stok terbaru');
    }
  }

  /// Widget judul kecil untuk memisahkan tiap bagian di halaman checkout.
  Widget _judulBagian(String teks, {Color warna = AppColors.textMuted}) =>
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(teks,
            style: TextStyle(
                color: warna,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6)),
      );

  @override
  Widget build(BuildContext context) {
    // Pantau isi keranjang dan data pengguna yang sedang login
    final cart = context.watch<CartViewModel>();
    final user = context.watch<AuthViewModel>().user;
    // Pisahkan item yang jumlahnya melebihi stok dan item yang stoknya masih aman
    final masalah = cart.itemBermasalah;
    final adaMasalah = masalah.isNotEmpty;
    final aman = cart.items.where((i) => i.quantity <= i.book.stock).toList();
    // Ambil nama bonus merchandise jika memenuhi syarat
    final bonus = cart.merchDidapat;

    // Siapkan pesan banner error jika ada stok berubah atau gagal checkout
    String pesanBanner = _pesanGagal ?? '';
    if (adaMasalah) {
      final b = masalah.first.book;
      pesanBanner =
          'Stok terbaru buku "${b.title}" saat ini tinggal ${b.stock}. Kurangi jumlah pesananmu untuk melanjutkan.';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout Simulasi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [
          // Tampilkan banner error jika ada masalah stok/checkout, atau info mode simulasi jika aman
          if (adaMasalah || _pesanGagal != null) ...[
            InfoBox(
              jenis: JenisInfo.error,
              judul: adaMasalah
                  ? 'Checkout Gagal - Stok Berubah!'
                  : 'Checkout Gagal',
              pesan: pesanBanner,
            ),
          ] else
            const InfoBox(
              jenis: JenisInfo.info,
              judul: 'Mode Checkout Simulasi',
              pesan:
                  'Tanpa payment gateway. Stok otomatis berkurang & pesanan langsung tercatat di riwayat pesanan.',
            ),
          // Jika ada item dengan stok tidak cukup, tampilkan daftar item bermasalah & tombol penyesuaian
          if (adaMasalah) ...[
            _judulBagian('PERLU PENYESUAIAN (${masalah.length} ITEM)',
                warna: AppColors.errorText),
            for (final item in masalah)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.error),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        BookCover(
                          url: item.book.coverUrl,
                          judul: item.book.title,
                          penulis: item.book.author,
                          lebar: 44,
                          tinggi: 60,
                          radius: 4,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.book.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              Text(
                                  '${item.book.author} • ${formatRupiah(item.book.price)}',
                                  style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 12)),
                              const SizedBox(height: 4),
                              Pill(
                                'Dipesan: ${item.quantity} • Sisa Stok: ${item.book.stock}',
                                latar: AppColors.errorBg,
                                warnaTeks: AppColors.errorText,
                                ukuranFont: 10,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Tombol untuk otomatis menyamakan jumlah pesanan dengan sisa stok atau hapus jika 0
                    FilledButton(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(38)),
                      onPressed: cart.isBekerja ? null : _sesuaikan,
                      child: Text(item.book.stock <= 0
                          ? 'Hapus Buku dari Keranjang'
                          : 'Sesuaikan Jumlah Otomatis ke ${item.book.stock} Buku'),
                    ),
                  ],
                ),
              ),
            // Tampilkan item lain yang stoknya masih mencukupi di bawah daftar bermasalah
            if (aman.isNotEmpty) ...[
              _judulBagian('STOK TERSEDIA', warna: AppColors.successText),
              for (final item in aman)
                KartuPutih(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      BookCover(
                        url: item.book.coverUrl,
                        judul: item.book.title,
                        penulis: item.book.author,
                        lebar: 44,
                        tinggi: 60,
                        radius: 4,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.book.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            Text(
                                '${item.quantity} buku × ${formatRupiah(item.book.price)}',
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 12)),
                            Text(
                                'Stok aman (tersedia: ${item.book.stock})',
                                style: const TextStyle(
                                    color: AppColors.successText,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ] else ...[
            // Jika semua stok aman, tampilkan data pemesan, rincian buku, bonus, dan total harga
            _judulBagian('DATA PEMESAN'),
            KartuPutih(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.name ?? '-',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text('${user?.email ?? '-'} • Akun Pengguna',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
            _judulBagian('RINCIAN BUKU (${cart.totalQuantity} EKSEMPLAR)'),
            KartuPutih(
              child: Column(
                children: [
                  // Tampilkan satu baris per judul buku beserta subtotalnya
                  for (final item in cart.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                                '${item.book.title} (×${item.quantity})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                          ),
                          Text(formatRupiah(item.subtotal),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                        ],
                      ),
                    ),
                  // Tampilkan kotak bonus gratis jika total buku memenuhi tier merchandise
                  if (bonus != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.accent100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accent200),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                                'Bonus Tier ${cart.bonus?.tier ?? 1}: $bonus',
                                style: const TextStyle(
                                    color: AppColors.accent700,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12)),
                          ),
                          const Text('GRATIS',
                              style: TextStyle(
                                  color: AppColors.successText,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Kartu ringkasan biaya dan total pembayaran simulasi
            KartuPutih(
              child: Column(
                children: [
                  _baris('Subtotal Buku', formatRupiah(cart.totalHarga)),
                  const SizedBox(height: 6),
                  _baris('Biaya Transaksi (Simulasi)', 'Rp 0',
                      warnaNilai: AppColors.successText),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Simulasi',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      Text(formatRupiah(cart.totalHarga),
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 20)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      // Tombol konfirmasi checkout tetap di bagian bawah layar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Peringatan singkat di atas tombol jika stok masih bermasalah
              if (adaMasalah)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Sesuaikan stok buku terlebih dahulu',
                        style: TextStyle(
                            color: AppColors.errorText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              // Tombol konfirmasi (dinonaktifkan jika ada masalah stok, sedang loading, atau keranjang kosong)
              FilledButton(
                onPressed: (adaMasalah || cart.isBekerja || cart.items.isEmpty)
                    ? null
                    : _konfirmasi,
                child: cart.isBekerja && !adaMasalah
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(adaMasalah
                        ? 'Konfirmasi Checkout (Nonaktif)'
                        : 'Konfirmasi Pesanan Simulasi'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper untuk menampilkan satu baris label di kiri dan nilai di kanan.
  Widget _baris(String kiri, String kanan, {Color? warnaNilai}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(kiri,
              style:
                  const TextStyle(color: AppColors.textMuted, fontSize: 13)),
          Text(kanan,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: warnaNilai ?? AppColors.textInk)),
        ],
      );
}

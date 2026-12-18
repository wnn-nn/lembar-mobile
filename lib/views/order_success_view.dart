import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../models/order_model.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'orders_view.dart';
import 'widgets/common_widgets.dart';

/// Pesanan Simulasi Berhasil (M11).
class OrderSuccessView extends StatelessWidget {
  final OrderModel pesanan;

  const OrderSuccessView({super.key, required this.pesanan});

  @override
  Widget build(BuildContext context) {
    // Cegah tombol back sistem agar tidak kembali ke halaman checkout yang keranjangnya sudah kosong
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 28),
                // Tampilkan ikon centang hijau tanda pesanan berhasil
                const Center(
                  child: IkonBulat(Icons.check_rounded,
                      warnaIkon: Colors.white,
                      latar: AppColors.success,
                      ukuran: 92),
                ),
                const SizedBox(height: 16),
                // Judul utama sukses pesanan
                const Text('Pesanan Simulasi Berhasil!',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                // Keterangan bahwa stok sudah dikurangi dan keranjang dikosongkan
                const Text(
                    'Stok buku telah dikurangi & keranjang dikosongkan.',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 20),
                // Kartu putih berisi rincian pesanan
                Expanded(
                  child: KartuPutih(
                    child: ListView(
                      children: [
                        // Baris nomor pesanan
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('NOMOR PESANAN',
                                style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700)),
                            Text(pesanan.nomor,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const Divider(height: 22),
                        // Tampilkan daftar setiap buku yang dipesan beserta subtotalnya
                        for (final item in pesanan.items)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                      '${item.title} (×${item.quantity})',
                                      style: const TextStyle(fontSize: 13)),
                                ),
                                Text(formatRupiah(item.subtotal),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                              ],
                            ),
                          ),
                        // Jika pesanan mendapat bonus merchandise, tampilkan kotak info emas
                        if (pesanan.merchName != null) ...[
                          const SizedBox(height: 10),
                          InfoBox(
                            jenis: JenisInfo.emas,
                            judul: 'Bonus Didapat',
                            pesan: '1× ${pesanan.merchName} (Gratis)',
                          ),
                        ],
                        const Divider(height: 26),
                        // Baris total harga simulasi pesanan
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Simulasi',
                                style:
                                    TextStyle(fontWeight: FontWeight.w800)),
                            Text(formatRupiah(pesanan.totalPrice),
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 20)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('Pesanan tercatat di Riwayat Pesanan',
                            style: TextStyle(
                                color: AppColors.successText,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Tombol untuk melihat daftar riwayat pesanan
                FilledButton(
                  onPressed: () {
                    // Kembali ke halaman utama, pindah ke tab Profil, lalu buka Riwayat Pesanan
                    final nav = Navigator.of(context);
                    final tab = context.read<TabViewModel>();
                    nav.popUntil((r) => r.isFirst);
                    tab.pilih(4);
                    nav.push(
                      MaterialPageRoute(builder: (_) => const OrdersView()),
                    );
                  },
                  child: const Text('Lihat Riwayat Pesanan'),
                ),
                const SizedBox(height: 10),
                // Tombol untuk kembali langsung ke tab Beranda
                OutlinedButton(
                  onPressed: () {
                    // Tutup semua halaman tumpukan dan pilih tab Beranda (indeks 0)
                    final nav = Navigator.of(context);
                    final tab = context.read<TabViewModel>();
                    nav.popUntil((r) => r.isFirst);
                    tab.pilih(0);
                  },
                  child: const Text('Kembali ke Beranda'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

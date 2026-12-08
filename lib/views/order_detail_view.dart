import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../models/order_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/order_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'widgets/book_cover.dart';
import 'widgets/common_widgets.dart';
import 'widgets/state_views.dart';

/// Detail Pesanan (M21). Memakai FutureBuilder untuk mengambil data dari
/// GET /api/orders/:id; data dari daftar dipakai sebagai cadangan.
class OrderDetailView extends StatefulWidget {
  final OrderModel pesananAwal;

  const OrderDetailView({super.key, required this.pesananAwal});

  @override
  State<OrderDetailView> createState() => _OrderDetailViewState();
}

class _OrderDetailViewState extends State<OrderDetailView> {
  late Future<OrderModel> _masaDepan;

  @override
  void initState() {
    super.initState();
    _masaDepan =
        context.read<OrderViewModel>().ambilDetail(widget.pesananAwal.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<OrderModel>(
        future: _masaDepan,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          // kalau gagal ambil detail, tetap tampilkan data dari daftar
          return _isi(context, snapshot.data ?? widget.pesananAwal);
        },
      ),
    );
  }

  Widget _isi(BuildContext context, OrderModel p) {
    final user = context.watch<AuthViewModel>().user;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.success),
                ),
                child: Column(
                  children: [
                    Container(
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(10)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(p.nomor,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16)),
                              const Pill('Selesai',
                                  latar: AppColors.successBg,
                                  warnaTeks: AppColors.successText),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('Tanggal: ${formatTanggalJam(p.createdAt)}',
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 12)),
                          if (user != null)
                            Text('Pemesan: ${user.name} (Pengguna)',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12)),
                          const SizedBox(height: 6),
                          const Text(
                              'Transaksi simulasi tercatat di Riwayat Pesanan',
                              style: TextStyle(
                                  color: AppColors.infoText,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Daftar Novel (${p.totalQuantity} Eksemplar)',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 8),
              if (p.items.isEmpty)
                const Text('Rincian buku tidak tersedia.',
                    style: TextStyle(color: AppColors.textMuted)),
              for (final item in p.items) ...[
                KartuPutih(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      BookCover(
                        url: null,
                        judul: item.title,
                        lebar: 40,
                        tinggi: 54,
                        radius: 4,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13)),
                            Text(
                                '${item.quantity} × ${formatRupiah(item.price)}',
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 11)),
                          ],
                        ),
                      ),
                      Text(formatRupiah(item.subtotal),
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (p.merchName != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accent100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.accent200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('BONUS MERCHANDISE DIDAPAT',
                                style: TextStyle(
                                    color: AppColors.accent700,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5)),
                            const SizedBox(height: 2),
                            Text(p.merchName!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      const Pill('GRATIS',
                          latar: AppColors.accent,
                          warnaTeks: AppColors.textInk),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              KartuPutih(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Subtotal (${p.totalQuantity} Buku)',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 13)),
                        Text(formatRupiah(p.totalPrice),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                      ],
                    ),
                    if (p.merchName != null) ...[
                      const SizedBox(height: 6),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Bonus Merchandise',
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 13)),
                          Text('Rp 0 (Gratis)',
                              style: TextStyle(
                                  color: AppColors.successText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                        ],
                      ),
                    ],
                    const Divider(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Transaksi',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        Text(formatRupiah(p.totalPrice),
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 18)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: FilledButton(
              onPressed: () {
                final nav = Navigator.of(context);
                final tab = context.read<TabViewModel>();
                nav.popUntil((r) => r.isFirst);
                tab.pilih(0);
              },
              child: const Text('Kembali ke Beranda Lembar'),
            ),
          ),
        ),
      ],
    );
  }
}

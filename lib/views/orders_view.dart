import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../models/order_model.dart';
import '../viewmodels/order_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'order_detail_view.dart';
import 'widgets/common_widgets.dart';
import 'widgets/state_views.dart';

/// Riwayat Pesanan (M12) dan keadaan kosong (M26). Dibuka dari menu Profil.
class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<OrderViewModel>().muat();
    });
  }

  /// Contoh: "Laut Bercerita (×2), Serial Bumi (×1)" atau "Cantik Itu Luka (×2) + 3 buku lainnya".
  String _ringkasan(OrderModel p) {
    if (p.items.isEmpty) return '${p.totalQuantity} buku';
    if (p.items.length <= 2) {
      return p.items.map((i) => '${i.title} (×${i.quantity})').join(', ');
    }
    final pertama = p.items.first;
    final sisa = p.totalQuantity - pertama.quantity;
    return '${pertama.title} (×${pertama.quantity}) + $sisa buku lainnya';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrderViewModel>();

    Widget isi;
    if (vm.isLoading && vm.daftar.isEmpty) {
      isi = const LoadingView();
    } else if (vm.pesanError != null && vm.daftar.isEmpty) {
      isi = ErrorView(pesan: vm.pesanError!, onCobaLagi: vm.muat);
    } else if (vm.daftar.isEmpty) {
      isi = EmptyView(
        ikon: Icons.receipt_long_outlined,
        judul: 'Belum Ada Pesanan',
        keterangan:
            'Riwayat checkout simulasi dan bonus merchandise kamu akan muncul di sini.',
        aksi: Column(
          children: [
            const InfoBox(
              jenis: JenisInfo.emas,
              pesan:
                  'Pesan ≥ 3 Buku → Gratis Bookmark\nPesan ≥ 5 Buku → Gratis Canvas Tote Bag!',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final nav = Navigator.of(context);
                final tab = context.read<TabViewModel>();
                nav.popUntil((r) => r.isFirst);
                tab.pilih(1);
              },
              child: const Text('Mulai Belanja Novel →'),
            ),
          ],
        ),
      );
    } else {
      isi = RefreshIndicator(
        color: AppColors.primary,
        onRefresh: vm.muat,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          itemCount: vm.daftar.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final p = vm.daftar[index];
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => OrderDetailView(pesananAwal: p)),
              ),
              child: KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p.nomor,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 13)),
                        const Pill('Simulasi Selesai',
                            latar: AppColors.successBg,
                            warnaTeks: AppColors.successText),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('${formatTanggal(p.createdAt)} • ${p.totalQuantity} Buku',
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 11)),
                    const Divider(height: 20),
                    Text(_ringkasan(p),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                    if (p.merchName != null) ...[
                      const SizedBox(height: 8),
                      Pill('Bonus: ${p.merchName}',
                          latar: AppColors.accent100,
                          warnaTeks: AppColors.accent700,
                          ikon: Icons.card_giftcard),
                    ],
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(formatRupiah(p.totalPrice),
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 16)),
                        const Text('Detail →',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isi,
    );
  }
}

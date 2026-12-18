import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import 'common_widgets.dart';

/// Tampilan saat data sedang dimuat.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    // Tampilkan indikator putar loading di tengah layar
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}

/// Kotak abu-abu berdenyut untuk skeleton loading.
class SkeletonBox extends StatefulWidget {
  final double? tinggi;
  final double? lebar;
  final double radius;

  const SkeletonBox({super.key, this.tinggi, this.lebar, this.radius = 8});

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  // Controller animasi denyut bolak-balik untuk efek loading skeleton
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    // Hentikan animasi saat widget tidak lagi tampil
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Animasi transparansi halus dari 45% ke 100%
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_anim),
      child: Container(
        width: widget.lebar,
        height: widget.tinggi,
        decoration: BoxDecoration(
          color: const Color(0xFFEDE4DC),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Grid skeleton untuk katalog yang sedang dimuat.
class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({super.key});

  @override
  Widget build(BuildContext context) {
    // Tampilkan 4 kartu skeleton tiruan dalam grid 2 kolom
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.5,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SkeletonBox(lebar: double.infinity)),
            SizedBox(height: 8),
            SkeletonBox(tinggi: 12, lebar: 90),
            SizedBox(height: 6),
            SkeletonBox(tinggi: 10, lebar: 60),
            SizedBox(height: 10),
            SkeletonBox(tinggi: 34, lebar: double.infinity),
          ],
        ),
      ),
    );
  }
}

/// Tampilan saat terjadi kesalahan (gagal memuat), dengan tombol coba lagi.
class ErrorView extends StatelessWidget {
  final String pesan;
  final VoidCallback onCobaLagi;
  final String judul;

  const ErrorView({
    super.key,
    required this.pesan,
    required this.onCobaLagi,
    this.judul = 'Gagal Memuat Data',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon tanda seru merah di tengah atas
            const IkonBulat(Icons.priority_high_rounded,
                warnaIkon: AppColors.error, latar: AppColors.errorBg),
            const SizedBox(height: 16),
            // Judul kesalahan
            Text(judul,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            // Pesan detail error untuk pengguna
            Text(pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, height: 1.4)),
            const SizedBox(height: 20),
            // Tombol untuk mencoba memuat ulang data
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size(200, 46)),
              onPressed: onCobaLagi,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Muat Ulang'),
            ),
            const SizedBox(height: 12),
            const Text('Layanan sedang sibuk • Coba sesaat lagi',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

/// Tampilan saat daftar kosong (favorit kosong, pencarian tidak ketemu, dll).
class EmptyView extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String? keterangan;
  final Widget? aksi;

  const EmptyView({
    super.key,
    required this.ikon,
    required this.judul,
    this.keterangan,
    this.aksi,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon bulat penanda data masih kosong
            IkonBulat(ikon, ukuran: 88),
            const SizedBox(height: 16),
            // Judul keadaan kosong
            Text(judul,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            // Keterangan tambahan jika parameter keterangan diisi
            if (keterangan != null) ...[
              const SizedBox(height: 6),
              Text(keterangan!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textMuted, height: 1.4)),
            ],
            // Tombol atau widget aksi lanjutan jika disediakan (misal "Jelajahi Katalog")
            if (aksi != null) ...[
              const SizedBox(height: 20),
              aksi!,
            ],
          ],
        ),
      ),
    );
  }
}

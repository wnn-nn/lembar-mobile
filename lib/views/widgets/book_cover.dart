import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import 'common_widgets.dart';

/// Gambar cover buku. Kalau URL kosong atau gagal dimuat, tampil cover
/// placeholder berwarna (judul + penulis), seperti di desain Figma.
/// Buku dengan stok habis tampil abu-abu dengan label "STOK HABIS".
class BookCover extends StatelessWidget {
  final String? url;
  final String judul;
  final String penulis;
  final double? tinggi;
  final double? lebar;
  final double radius;
  final bool habis;
  final bool tampilLabelHabis;

  const BookCover({
    super.key,
    required this.url,
    required this.judul,
    this.penulis = '',
    this.tinggi,
    this.lebar,
    this.radius = 8,
    this.habis = false,
    this.tampilLabelHabis = true,
  });

  // Widget cover pengganti saat URL gambar kosong atau gagal dimuat
  Widget _placeholder() {
    // Pilih warna abu-abu jika stok habis, atau warna unik yang konsisten berdasarkan judul buku
    final warna = habis
        ? AppColors.coverHabis
        : AppColors.coverColors[judul.codeUnits.fold<int>(0, (a, b) => a + b) %
            AppColors.coverColors.length];

    return Container(
      color: warna,
      padding: const EdgeInsets.all(8),
      child: LayoutBuilder(
        builder: (context, box) {
          // Hitung ukuran huruf judul secara proporsional terhadap lebar cover
          final ukuran = (box.maxWidth * 0.13).clamp(8.0, 18.0);
          return Column(
            children: [
              // Tampilkan judul buku huruf kapital di tengah cover
              Expanded(
                child: Center(
                  child: Text(
                    judul.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: ukuran,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              // Tampilkan nama penulis di bagian bawah jika tersedia dan tinggi cover mencukupi
              if (penulis.isNotEmpty && box.maxHeight > 70)
                Text(
                  penulis.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: ukuran * 0.6,
                    letterSpacing: 0.5,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alamat = url;
    // Muat gambar dari internet jika URL tersedia, kalau tidak atau gagal pakai placeholder
    final Widget gambar = (alamat == null || alamat.isEmpty)
        ? _placeholder()
        : Image.network(
            alamat,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _placeholder(),
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : Container(color: AppColors.subtle),
          );

    return SizedBox(
      width: lebar,
      height: tinggi,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            gambar,
            // Beri lapisan putih transparan agar gambar terlihat pudar saat stok habis
            if (habis && alamat != null && alamat.isNotEmpty)
              Container(color: Colors.white.withValues(alpha: 0.55)),
            // Tampilkan lencana merah "STOK HABIS" di tengah cover jika stok 0
            if (habis && tampilLabelHabis)
              const Center(
                child: Pill('STOK HABIS',
                    latar: AppColors.error,
                    warnaTeks: Colors.white,
                    ukuranFont: 10),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

/// Simbol Lembar ("Mark 3"): dua lembar tegak + satu lembar emas yang terbuka.
class LembarMark extends StatelessWidget {
  final double tinggi;
  final Color warnaTegak;
  final Color warnaEmas;

  const LembarMark({
    super.key,
    this.tinggi = 32,
    this.warnaTegak = AppColors.primary,
    this.warnaEmas = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    // Gambar simbol logo menggunakan CustomPaint agar tajam di semua ukuran layar
    return SizedBox(
      width: tinggi,
      height: tinggi,
      child: CustomPaint(painter: _MarkPainter(warnaTegak, warnaEmas)),
    );
  }
}

// Pelukis kustom untuk menggambar 3 lembar buku pada logo Lembar
class _MarkPainter extends CustomPainter {
  final Color warnaTegak;
  final Color warnaEmas;
  _MarkPainter(this.warnaTegak, this.warnaEmas);

  @override
  void paint(Canvas canvas, Size size) {
    // Hitung ukuran lebar dan radius sudut tiap lembar berdasarkan ukuran kanvas
    final w = size.width;
    final h = size.height;
    final lebar = w * 0.24;
    final sudut = Radius.circular(lebar * 0.3);
    final cat = Paint()..color = warnaTegak;

    // Gambar lembar tegak pertama (paling kiri)
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, h * 0.05, lebar, h * 0.9), sudut),
      cat,
    );
    // Gambar lembar tegak kedua (tengah)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.34, h * 0.05, lebar, h * 0.9), sudut),
      cat,
    );

    // Gambar lembar ketiga berwarna emas yang dimiringkan ke kanan
    canvas.save();
    canvas.translate(w * 0.84, h * 0.5);
    canvas.rotate(0.3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: lebar, height: h * 0.9),
        sudut,
      ),
      Paint()..color = warnaEmas,
    );
    canvas.restore();
  }

  @override
  // Gambar ulang hanya jika warna logo berubah
  bool shouldRepaint(covariant _MarkPainter old) =>
      old.warnaTegak != warnaTegak || old.warnaEmas != warnaEmas;
}

/// Simbol + tulisan "Lembar" (lockup horizontal).
class LembarWordmark extends StatelessWidget {
  final double tinggi;
  final bool terbalik; // true = untuk latar burgundy (teks putih)

  const LembarWordmark({super.key, this.tinggi = 28, this.terbalik = false});

  @override
  Widget build(BuildContext context) {
    // Susun simbol logo dan tulisan "Lembar" secara horizontal
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LembarMark(
          tinggi: tinggi,
          warnaTegak: terbalik ? Colors.white : AppColors.primary,
        ),
        SizedBox(width: tinggi * 0.25),
        Text(
          'Lembar',
          style: TextStyle(
            fontSize: tinggi * 0.95,
            fontWeight: FontWeight.w800,
            color: terbalik ? Colors.white : AppColors.textInk,
            height: 1,
          ),
        ),
      ],
    );
  }
}

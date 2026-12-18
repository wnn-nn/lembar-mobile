import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

/// Lencana kecil berbentuk pil (genre, status, bonus, dll).
class Pill extends StatelessWidget {
  final String teks;
  final Color latar;
  final Color warnaTeks;
  final IconData? ikon;
  final double ukuranFont;

  const Pill(
    this.teks, {
    super.key,
    this.latar = AppColors.primary50,
    this.warnaTeks = AppColors.primary,
    this.ikon,
    this.ukuranFont = 11,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tampilkan ikon di sebelah kiri teks jika parameter ikon diisi
          if (ikon != null) ...[
            Icon(ikon, size: ukuranFont + 2, color: warnaTeks),
            const SizedBox(width: 4),
          ],
          // Teks di dalam pil dipotong dengan elipsis jika terlalu panjang
          Flexible(
            child: Text(
              teks,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: warnaTeks,
                fontSize: ukuranFont,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lencana stok buku: hijau (tersedia), kuning (sisa <= 3), merah (habis).
class StokBadge extends StatelessWidget {
  final int stok;
  final double ukuranFont;

  const StokBadge(this.stok, {super.key, this.ukuranFont = 10});

  @override
  Widget build(BuildContext context) {
    // Jika stok habis (0 atau kurang), tampilkan pill merah
    if (stok <= 0) {
      return Pill('Stok: 0',
          latar: AppColors.errorBg,
          warnaTeks: AppColors.errorText,
          ukuranFont: ukuranFont);
    }
    // Jika stok menipis (1 sampai 3), tampilkan pill peringatan kuning
    if (stok <= 3) {
      return Pill('Sisa Stok: $stok',
          latar: AppColors.warningBg,
          warnaTeks: AppColors.warningText,
          ukuranFont: ukuranFont);
    }
    // Jika stok aman (> 3), tampilkan pill hijau
    return Pill('Stok: $stok',
        latar: AppColors.successBg,
        warnaTeks: AppColors.successText,
        ukuranFont: ukuranFont);
  }
}

enum JenisInfo { info, sukses, peringatan, error, emas }

/// Kotak informasi berwarna (info biru, sukses hijau, peringatan kuning, error merah).
class InfoBox extends StatelessWidget {
  final JenisInfo jenis;
  final String? judul;
  final String pesan;
  final IconData? ikon;

  const InfoBox({
    super.key,
    this.jenis = JenisInfo.info,
    this.judul,
    required this.pesan,
    this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    // Variabel warna latar, teks, garis tepi, dan ikon bawaan sesuai jenis info
    late Color latar;
    late Color teks;
    late Color garis;
    late IconData ikonBawaan;
    // Pilih palet warna dan ikon berdasarkan jenis kotak informasi
    switch (jenis) {
      case JenisInfo.info:
        latar = AppColors.infoBg;
        teks = AppColors.infoText;
        garis = AppColors.info.withValues(alpha: 0.35);
        ikonBawaan = Icons.info_outline;
        break;
      case JenisInfo.sukses:
        latar = AppColors.successBg;
        teks = AppColors.successText;
        garis = AppColors.success.withValues(alpha: 0.35);
        ikonBawaan = Icons.check_circle_outline;
        break;
      case JenisInfo.peringatan:
        latar = AppColors.warningBg;
        teks = AppColors.warningText;
        garis = AppColors.warning.withValues(alpha: 0.4);
        ikonBawaan = Icons.warning_amber_rounded;
        break;
      case JenisInfo.error:
        latar = AppColors.errorBg;
        teks = AppColors.errorText;
        garis = AppColors.error.withValues(alpha: 0.5);
        ikonBawaan = Icons.error_outline;
        break;
      case JenisInfo.emas:
        latar = AppColors.accent100;
        teks = AppColors.accent700;
        garis = AppColors.accent200;
        ikonBawaan = Icons.card_giftcard;
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: garis),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tampilkan ikon kustom jika ada, kalau tidak pakai ikon bawaan jenisnya
          Icon(ikon ?? ikonBawaan, size: 18, color: teks),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tampilkan judul tebal jika parameter judul diisi
                if (judul != null)
                  Text(judul!,
                      style: TextStyle(
                          color: teks,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                if (judul != null) const SizedBox(height: 2),
                // Tampilkan isi pesan informasi
                Text(pesan,
                    style: TextStyle(
                        color: teks, fontSize: 12, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu putih berbingkai (pembungkus bagian-bagian layar).
class KartuPutih extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? warnaGaris;

  const KartuPutih({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.warnaGaris,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warnaGaris ?? AppColors.border),
      ),
      child: child,
    );
  }
}

/// Lingkaran berikon (dipakai di dialog dan tampilan kosong).
class IkonBulat extends StatelessWidget {
  final IconData ikon;
  final Color warnaIkon;
  final Color latar;
  final double ukuran;

  const IkonBulat(
    this.ikon, {
    super.key,
    this.warnaIkon = AppColors.primary,
    this.latar = AppColors.primary50,
    this.ukuran = 72,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: latar, shape: BoxShape.circle),
      child: Icon(ikon, color: warnaIkon, size: ukuran * 0.42),
    );
  }
}

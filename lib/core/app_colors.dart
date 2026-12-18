import 'package:flutter/material.dart';

/// Token warna "Lembar Design System v1.0" (Figma, Part 1 - Foundations).
/// Aturan 60-30-10: 60% krem/putih, 30% burgundy, 10% honey gold.
/// Kalau desain Figma berubah, cukup ubah nilai di file ini.
class AppColors {
  // Primary - Deep Burgundy (warna utama merek untuk tombol dan sorotan)
  static const Color primary50 = Color(0xFFFDF2F4);
  static const Color primary100 = Color(0xFFFDECEF);
  static const Color primary200 = Color(0xFFF4C7D0);
  static const Color primary400 = Color(0xFFA12D48);
  static const Color primary = Color(0xFF7A1C32); // primary-500
  static const Color primary600 = Color(0xFF631527); // hover
  static const Color primary700 = Color(0xFF4D0F1E); // pressed

  // Accent - Honey Gold (warna aksen untuk lencana, bintang, atau promo)
  static const Color accent50 = Color(0xFFFFFBF0);
  static const Color accent100 = Color(0xFFFEF6E4);
  static const Color accent200 = Color(0xFFF2D79B);
  static const Color accent = Color(0xFFE5A024); // accent-500
  static const Color accent600 = Color(0xFFCC8A14);
  static const Color accent700 = Color(0xFF9E680D); // teks emas di atas terang

  // Netral & permukaan (warna latar belakang, kartu, garis batas, dan teks)
  static const Color surface = Color(0xFFFFFFFF); // kartu
  static const Color canvas = Color(0xFFFDFBF7); // latar utama
  static const Color subtle = Color(0xFFF7F1E7); // section alt, skeleton
  static const Color border = Color(0xFFEDE4DC);
  static const Color borderStrong = Color(0xFFDFD2C5);
  static const Color textMuted = Color(0xFF7A6B6E);
  static const Color textBody = Color(0xFF473539);
  static const Color textInk = Color(0xFF221518);

  // Status (warna indikator berhasil, peringatan, gagal, dan informasi)
  static const Color success = Color(0xFF16A34A);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color successText = Color(0xFF15803D);
  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFF92400E);
  static const Color error = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color errorText = Color(0xFFB91C1C);
  static const Color info = Color(0xFF2563EB);
  static const Color infoBg = Color(0xFFDBEAFE);
  static const Color infoText = Color(0xFF1D4ED8);

  // Nama lama (alias) agar kode lain tetap jalan
  static const Color background = canvas;
  static const Color textDark = textInk;
  static const Color textGrey = textMuted;
  static const Color danger = error;
  static const Color primaryDark = primary700;

  /// Warna cover placeholder (dipilih dari judul buku).
  // Daftar warna cadangan jika buku tidak memiliki gambar sampul.
  static const List<Color> coverColors = [
    Color(0xFF1E4E8C), // biru
    Color(0xFF5B2A86), // ungu
    Color(0xFF1F5A44), // hijau tua
    Color(0xFF1F5A63), // teal
    Color(0xFF9A3412), // karat
    Color(0xFF3F3F6B), // indigo
  ];
  // Warna sampul abu-abu dipakai saat stok buku sudah habis.
  static const Color coverHabis = Color(0xFF6B7280);
}

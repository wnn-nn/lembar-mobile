import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema global aplikasi mengikuti Lembar Design System.
class AppTheme {
  /// Font UI: Open Sauce Sans. Kalau file font belum ditambahkan
  /// (lihat README bagian "Font"), Flutter memakai font bawaan.
  static const String fontUtama = 'OpenSauceSans';

  // Menghasilkan objek ThemeData yang dipakai oleh MaterialApp.
  static ThemeData get tema {
    // Susun skema warna utama aplikasi berdasarkan palet AppColors.
    final skema = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.error,
    );

    // Fungsi bantu untuk membuat garis tepi kotak input dengan sudut membulat 8px.
    OutlineInputBorder garis(Color warna, [double lebar = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: warna, width: lebar),
        );

    // Kembalikan pengaturan tema lengkap untuk seluruh komponen UI.
    return ThemeData(
      // Aktifkan desain Material 3 terbaru.
      useMaterial3: true,
      // Gunakan font default Open Sauce Sans di seluruh teks.
      fontFamily: fontUtama,
      colorScheme: skema,
      // Warna latar belakang dasar tiap halaman.
      scaffoldBackgroundColor: AppColors.canvas,
      // Warna garis pemisah antar bagian.
      dividerColor: AppColors.border,
      // Atur tampilan standar AppBar (header atas layar).
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: fontUtama,
          color: AppColors.textInk,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      // Atur tampilan standar kotak input teks (TextField / TextFormField).
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.canvas,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: garis(AppColors.borderStrong),
        enabledBorder: garis(AppColors.borderStrong),
        focusedBorder: garis(AppColors.primary, 1.5),
        errorBorder: garis(AppColors.error),
        focusedErrorBorder: garis(AppColors.error, 1.5),
        errorStyle: const TextStyle(
            color: AppColors.errorText,
            fontSize: 12,
            fontWeight: FontWeight.w600),
      ),
      // Atur gaya tombol utama berwarna penuh (FilledButton).
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.subtle,
          disabledForegroundColor: AppColors.textMuted,
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
              fontFamily: fontUtama, fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      // Atur gaya tombol sekunder bergaris tepi (OutlinedButton).
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textInk,
          backgroundColor: AppColors.surface,
          minimumSize: const Size.fromHeight(46),
          side: const BorderSide(color: AppColors.borderStrong),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
              fontFamily: fontUtama, fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      // Atur gaya tombol teks tanpa kotak latar (TextButton).
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(
              fontFamily: fontUtama, fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
      // Atur gaya bilah navigasi bawah (NavigationBar).
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary50,
        height: 64,
        // Ubah warna ikon navigasi saat tab sedang dipilih atau tidak dipilih.
        iconTheme: WidgetStateProperty.resolveWith((estados) {
          final aktif = estados.contains(WidgetState.selected);
          return IconThemeData(
            color: aktif ? AppColors.primary : AppColors.textMuted,
            size: 22,
          );
        }),
        // Ubah warna dan ketebalan label teks tab navigasi sesuai status aktif.
        labelTextStyle: WidgetStateProperty.resolveWith((estados) {
          final aktif = estados.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontUtama,
            fontSize: 11,
            fontWeight: aktif ? FontWeight.w700 : FontWeight.w600,
            color: aktif ? AppColors.primary : AppColors.textMuted,
          );
        }),
      ),
    );
  }
}

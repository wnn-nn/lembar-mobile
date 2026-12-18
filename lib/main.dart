import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_config.dart';
import 'core/app_theme.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/book_service.dart';
import 'services/cart_service.dart';
import 'services/favorite_service.dart';
import 'services/mock_api_client.dart';
import 'services/order_service.dart';
import 'services/session_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/book_viewmodel.dart';
import 'viewmodels/cart_viewmodel.dart';
import 'viewmodels/favorite_viewmodel.dart';
import 'viewmodels/order_viewmodel.dart';
import 'viewmodels/tab_viewmodel.dart';
import 'views/splash_view.dart';

// Titik masuk utama saat aplikasi Flutter dijalankan.
void main() {
  // Jalankan widget root aplikasi (LembarApp).
  runApp(const LembarApp());
}

// Widget utama aplikasi yang menyimpan state service dan provider global.
class LembarApp extends StatefulWidget {
  const LembarApp({super.key});

  @override
  State<LembarApp> createState() => _LembarAppState();
}

class _LembarAppState extends State<LembarApp> {
  // Satu pemanggil API dipakai bersama oleh semua service.
  // Ganti ApiConfig.pakaiDataContoh untuk memilih data contoh atau Back-End asli.
  late final ApiClient _api =
      ApiConfig.pakaiDataContoh ? MockApiClient() : HttpApiClient();

  // Buat service buku sekali saja agar bisa dipakai ulang di berbagai layar.
  late final BookService _bookService = BookService(_api);

  @override
  Widget build(BuildContext context) {
    // Daftarkan semua service dan ViewModel ke seluruh pohon widget aplikasi.
    return MultiProvider(
      providers: [
        // Service dibagikan supaya layar (mis. pencarian & detail) bisa membuat ViewModel sendiri.
        Provider<BookService>.value(value: _bookService),

        // ViewModel yang hidup selama aplikasi berjalan
        // Daftarkan ViewModel autentikasi untuk mengurus login, register, dan sesi user.
        ChangeNotifierProvider(
          create: (_) =>
              AuthViewModel(_api, AuthService(_api), SessionService()),
        ),
        // Daftarkan ViewModel katalog buku untuk halaman beranda dan daftar buku.
        ChangeNotifierProvider(create: (_) => BookViewModel(_bookService)),
        // Daftarkan ViewModel daftar buku favorit.
        ChangeNotifierProvider(
            create: (_) => FavoriteViewModel(FavoriteService(_api))),
        // Daftarkan ViewModel keranjang belanja.
        ChangeNotifierProvider(
            create: (_) => CartViewModel(CartService(_api))),
        // Daftarkan ViewModel riwayat dan proses checkout pesanan.
        ChangeNotifierProvider(
            create: (_) => OrderViewModel(OrderService(_api))),
        // Daftarkan ViewModel untuk mengatur tab navigasi bawah yang sedang aktif.
        ChangeNotifierProvider(create: (_) => TabViewModel()),
      ],
      // Konfigurasi utama MaterialApp (judul, tema, dan halaman awal).
      child: MaterialApp(
        // Sembunyikan pita tulisan "DEBUG" di pojok kanan atas layar.
        debugShowCheckedModeBanner: false,
        // Judul aplikasi yang tampil di sistem operasi.
        title: 'Lembar',
        // Terapkan tema warna, huruf, dan tombol dari AppTheme.
        theme: AppTheme.tema,
        // Tentukan halaman pertama yang muncul saat aplikasi dibuka.
        home: const SplashView(),
      ),
    );
  }
}

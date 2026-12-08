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

void main() {
  runApp(const LembarApp());
}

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

  late final BookService _bookService = BookService(_api);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Service dibagikan supaya layar (mis. pencarian & detail) bisa membuat ViewModel sendiri.
        Provider<BookService>.value(value: _bookService),

        // ViewModel yang hidup selama aplikasi berjalan
        ChangeNotifierProvider(
          create: (_) =>
              AuthViewModel(_api, AuthService(_api), SessionService()),
        ),
        ChangeNotifierProvider(create: (_) => BookViewModel(_bookService)),
        ChangeNotifierProvider(
            create: (_) => FavoriteViewModel(FavoriteService(_api))),
        ChangeNotifierProvider(
            create: (_) => CartViewModel(CartService(_api))),
        ChangeNotifierProvider(
            create: (_) => OrderViewModel(OrderService(_api))),
        ChangeNotifierProvider(create: (_) => TabViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Lembar',
        theme: AppTheme.tema,
        home: const SplashView(),
      ),
    );
  }
}

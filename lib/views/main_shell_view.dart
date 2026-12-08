import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/book_viewmodel.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/tab_viewmodel.dart';
import 'cart_view.dart';
import 'catalog_view.dart';
import 'favorites_view.dart';
import 'home_view.dart';
import 'profile_view.dart';

/// Kerangka utama dengan navigasi bawah:
/// Beranda, Katalog, Favorit, Keranjang, Profil.
/// Untuk Tamu, tab Favorit/Keranjang/Profil memakai ikon gembok.
class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  @override
  void initState() {
    super.initState();
    // muat data publik begitu aplikasi terbuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final buku = context.read<BookViewModel>();
      buku.muatBeranda();
      buku.muatGenre();
      buku.muatKatalog();
      context.read<CartViewModel>().muatAturan();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<TabViewModel>();
    final tamu = !context.watch<AuthViewModel>().sudahLogin;
    final jumlahKeranjang = context.watch<CartViewModel>().totalQuantity;

    Widget ikonKeranjang(IconData ikon) => Badge(
          isLabelVisible: jumlahKeranjang > 0 && !tamu,
          backgroundColor: AppColors.accent,
          textColor: AppColors.textInk,
          label: Text('$jumlahKeranjang'),
          child: Icon(ikon),
        );

    return Scaffold(
      body: IndexedStack(
        index: tab.indexAktif,
        children: const [
          HomeView(),
          CatalogView(),
          FavoritesView(),
          CartView(),
          ProfileView(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: tab.indexAktif,
          onDestinationSelected: tab.pilih,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Katalog',
            ),
            NavigationDestination(
              icon: Icon(tamu ? Icons.lock_outline : Icons.favorite_border),
              selectedIcon: Icon(tamu ? Icons.lock : Icons.favorite),
              label: 'Favorit',
            ),
            NavigationDestination(
              icon: tamu
                  ? const Icon(Icons.lock_outline)
                  : ikonKeranjang(Icons.shopping_cart_outlined),
              selectedIcon: tamu
                  ? const Icon(Icons.lock)
                  : ikonKeranjang(Icons.shopping_cart),
              label: 'Keranjang',
            ),
            NavigationDestination(
              icon: Icon(tamu ? Icons.lock_outline : Icons.person_outline),
              selectedIcon: Icon(tamu ? Icons.lock : Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

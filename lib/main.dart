import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'screens/favorites_screen.dart';
import 'screens/magazine_screen.dart';
import 'screens/map_screen.dart';
import 'screens/search_screen.dart';
import 'services/favorites_service.dart';
import 'theme.dart';
import 'widgets/banner_ad_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 初期化で失敗してもアプリ自体は起動する（起動時クラッシュ防止）。
  try {
    // AdMob SDK の初期化（バナー広告の読み込み前に必要）。
    await MobileAds.instance.initialize();
  } catch (_) {}
  try {
    await FavoritesService.instance.init();
  } catch (_) {}
  runApp(const PetsumuApp());
}

class PetsumuApp extends StatelessWidget {
  const PetsumuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ペトスム',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('ja'),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 本文の下・ナビゲーションバーの上にバナー広告を常設する。
      // どちらのタブでも同じ位置に表示される。
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _index,
              children: const [
              SearchScreen(),
              MapScreen(),
              MagazineScreen(),
              FavoritesScreen(),
            ],
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'さがす'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: '地図'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined), label: 'マガジン'),
          NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'お気に入り'),
        ],
      ),
    );
  }
}

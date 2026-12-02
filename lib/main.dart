import 'dart:async';

import 'package:flutter/material.dart';

import 'ads/ad_slot.dart';
import 'ads/ads_service.dart';
import 'screens/favorites_screen.dart';
import 'screens/search_screen.dart';
import 'services/favorites_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FavoritesService.instance.init();
  runApp(const PetsumuApp());
  // 同意確認と広告SDKの初期化（起動は待たせない）
  unawaited(AdsService.instance.init());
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
      body: IndexedStack(
        index: _index,
        children: const [SearchScreen(), FavoritesScreen()],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BottomBannerAd(),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.search), label: 'さがす'),
              NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'お気に入り'),
            ],
          ),
        ],
      ),
    );
  }
}

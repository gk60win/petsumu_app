import 'package:flutter/material.dart';

import '../services/favorites_service.dart';
import '../services/fudo_api.dart';
import '../widgets/fudo_card.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = FudoApi();
    return Scaffold(
      appBar: AppBar(title: const Text('お気に入り')),
      body: ListenableBuilder(
        listenable: FavoritesService.instance,
        builder: (context, _) {
          final items = FavoritesService.instance.items;
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('気になる物件の ♡ をタップすると、ここに保存されます。',
                    textAlign: TextAlign.center),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: items.length,
            itemBuilder: (context, i) => FudoCard(
              fudo: items[i],
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => DetailScreen(fudo: items[i], api: api))),
            ),
          );
        },
      ),
    );
  }
}

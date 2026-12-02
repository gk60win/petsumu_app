import 'package:flutter/material.dart';

import '../models/fudo.dart';
import '../services/favorites_service.dart';
import '../theme.dart';

class FudoCard extends StatelessWidget {
  const FudoCard({super.key, required this.fudo, required this.onTap});
  final Fudo fudo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = fudo.spec;
    final sub = [s.shubetsu, s.madori?.split('/').first.trim(), s.mensekiLabel]
        .whereType<String>()
        .where((e) => e.isNotEmpty)
        .join(' ・ ');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              height: 110,
              child: fudo.thumbnail == null
                  ? const _NoImage()
                  : Image.network(fudo.thumbnail!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _NoImage()),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      _Tag(fudo.isRent ? '賃貸' : '売買',
                          fudo.isRent ? brandTeal : brandPink),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(s.priceLabel ?? '価格要問合せ',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: brandPink)),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(fudo.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, height: 1.3)),
                    if (sub.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade700)),
                    ],
                  ],
                ),
              ),
            ),
            ListenableBuilder(
              listenable: FavoritesService.instance,
              builder: (context, _) {
                final fav = FavoritesService.instance.contains(fudo.id);
                return IconButton(
                  tooltip: fav ? 'お気に入りから外す' : 'お気に入りに追加',
                  icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                      color: brandPink),
                  onPressed: () => FavoritesService.instance.toggle(fudo),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, this.color);
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6)),
        child: Text(text,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.bold)),
      );
}

class _NoImage extends StatelessWidget {
  const _NoImage();
  @override
  Widget build(BuildContext context) => Container(
        color: const Color(0xFFF1ECEE),
        alignment: Alignment.center,
        child: const Icon(Icons.pets, color: Colors.black26, size: 36),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../models/fudo.dart';
import '../services/favorites_service.dart';
import '../services/fudo_api.dart';
import '../services/links.dart';
import '../theme.dart';
import 'inquiry_screen.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.fudo, required this.api});
  final Fudo fudo;
  final FudoApi api;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Fudo _fudo = widget.fudo;
  bool _loading = true;
  String? _error;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final f = await widget.api.detail(widget.fudo.id);
      if (mounted) setState(() => _fudo = f);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = _fudo;
    final s = f.spec;
    final rows = <(String, String?)>[
      ('種別', s.shubetsu),
      (f.isRent ? '賃料' : '価格', s.priceLabel),
      if (f.isRent) ('共益費', s.kyoekihi == null ? null : formatYen(s.kyoekihi!)),
      if (f.isRent && s.price != null)
        ('月額合計', formatYen(s.price! + (s.kyoekihi ?? 0))),
      if (f.isRent) ('敷金', FudoSpec.monthsOrYen(s.shikikin)),
      if (f.isRent) ('礼金', FudoSpec.monthsOrYen(s.reikin)),
      ('間取り', s.madori),
      ('面積', s.mensekiLabel),
      ('築年月', s.chikunen),
      ('構造', s.kozo),
      ('階数', s.kaisu),
      ('向き', s.muki),
      ('所在地', s.address),
      ('交通', s.station),
      ('駐車場', s.chushajo),
      ('入居', s.nyukyo),
      ('状況', s.status),
      ('物件番号', s.bukkenNo),
    ].where((r) => r.$2 != null && r.$2!.trim().isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('物件詳細'),
        actions: [
          ListenableBuilder(
            listenable: FavoritesService.instance,
            builder: (context, _) {
              final fav = FavoritesService.instance.contains(f.id);
              return IconButton(
                tooltip: fav ? 'お気に入りから外す' : 'お気に入りに追加',
                icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                    color: brandPink),
                onPressed: () => FavoritesService.instance.toggle(f),
              );
            },
          ),
          if (f.link.isNotEmpty)
            IconButton(
              tooltip: '物件リンクをコピー',
              icon: const Icon(Icons.link),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: f.link));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('物件リンクをコピーしました')));
                }
              },
            ),
          if (f.link.isNotEmpty)
            IconButton(
              tooltip: 'サイトで見る',
              icon: const Icon(Icons.open_in_new),
              onPressed: () => openExternal(context, f.link),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _gallery(f),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.priceLabel ?? '価格要問合せ',
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: brandPink)),
                const SizedBox(height: 6),
                Text(f.title,
                    style: const TextStyle(fontSize: 16, height: 1.4)),
              ],
            ),
          ),
          const _Section('物件情報'),
          Card(
            child: Column(children: [
              for (final r in rows)
                ListTile(
                  dense: true,
                  title: Text(r.$1,
                      style: TextStyle(color: Colors.grey.shade700)),
                  trailing: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.6),
                    child: Text(r.$2!, textAlign: TextAlign.right),
                  ),
                ),
            ]),
          ),
          if (f.lat != null && f.lng != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextButton.icon(
                icon: const Icon(Icons.map_outlined),
                label: const Text('地図アプリで場所を見る'),
                onPressed: () => openExternal(context,
                    'https://www.google.com/maps/search/?api=1&query=${f.lat},${f.lng}'),
              ),
            ),
          if (s.shuhen != null) ...[
            const _Section('周辺環境'),
            _TextCard(s.shuhen!),
          ],
          if (_loading)
            const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Padding(padding: const EdgeInsets.all(16), child: Text(_error!))
          else if ((f.contentText ?? f.excerpt).trim().isNotEmpty) ...[
            const _Section('物件の説明'),
            _TextCard((f.contentText ?? f.excerpt).trim()),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.phone),
                label: const Text('電話'),
                onPressed: () => callShop(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('LINE'),
                onPressed: () => openExternal(context, AppConfig.lineUrl),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                icon: const Icon(Icons.mail_outline),
                label: const Text('問い合わせる'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => InquiryScreen(fudo: f, api: widget.api))),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _gallery(Fudo f) {
    final imgs = f.images.isNotEmpty
        ? f.images
        : [if (f.thumbnail != null) f.thumbnail!];
    if (imgs.isEmpty) {
      return Container(
          height: 220,
          color: const Color(0xFFF1ECEE),
          child: const Icon(Icons.pets, size: 64, color: Colors.black26));
    }
    return SizedBox(
      height: 260,
      child: Stack(children: [
        PageView.builder(
          itemCount: imgs.length,
          onPageChanged: (i) => setState(() => _imageIndex = i),
          itemBuilder: (_, i) => Image.network(imgs[i],
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, __, ___) =>
                  Container(color: const Color(0xFFF1ECEE))),
        ),
        if (imgs.length > 1)
          Positioned(
            right: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(10)),
              child: Text('${_imageIndex + 1} / ${imgs.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
          ),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      );
}

class _TextCard extends StatelessWidget {
  const _TextCard(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(text, style: const TextStyle(height: 1.6)),
        ),
      );
}

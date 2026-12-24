import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../services/links.dart';

/// ペットライフマガジン（コラム記事）一覧。タップでサイトの記事を開く。
class MagazineScreen extends StatefulWidget {
  const MagazineScreen({super.key});

  @override
  State<MagazineScreen> createState() => _MagazineScreenState();
}

class _Article {
  final String title;
  final String link;
  final String? image;
  final String dateLabel;
  const _Article(this.title, this.link, this.image, this.dateLabel);
}

class _MagazineScreenState extends State<MagazineScreen> {
  List<_Article> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // カテゴリ20 = ペットライフコラム
      final uri = Uri.parse(
          '${AppConfig.siteUrl}/wp-json/wp/v2/posts?categories=20&per_page=20&_embed=wp:featuredmedia');
      final res = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        throw Exception('記事を取得できませんでした（${res.statusCode}）');
      }
      final body = jsonDecode(utf8.decode(res.bodyBytes)) as List;
      final items = <_Article>[];
      for (final e in body.whereType<Map>()) {
        final title = _stripHtml(
            (e['title'] is Map ? e['title']['rendered'] : '')?.toString() ??
                '');
        final link = e['link']?.toString() ?? '';
        String? image;
        final embedded = e['_embedded'];
        if (embedded is Map) {
          final media = embedded['wp:featuredmedia'];
          if (media is List && media.isNotEmpty && media.first is Map) {
            image = media.first['source_url']?.toString();
          }
        }
        final date = DateTime.tryParse(e['date']?.toString() ?? '');
        items.add(_Article(
          title,
          link,
          image,
          date == null ? '' : '${date.year}/${date.month}/${date.day}',
        ));
      }
      if (mounted) setState(() => _items = items);
    } catch (e) {
      if (mounted) {
        setState(() => _error = '通信できませんでした。電波の良い場所でもう一度お試しください。');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static String _stripHtml(String s) => s
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&amp;', '&')
      .replaceAll('&#038;', '&')
      .replaceAll('&quot;', '"')
      .trim();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ペットライフマガジン')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!),
                    const SizedBox(height: 8),
                    FilledButton(onPressed: _load, child: const Text('再読み込み')),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: _items.length,
                    itemBuilder: (_, i) {
                      final a = _items[i];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => openExternal(context, a.link),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 110,
                                height: 84,
                                child: a.image == null
                                    ? Container(
                                        color: const Color(0xFFF1ECEE),
                                        alignment: Alignment.center,
                                        child: const Icon(Icons.pets,
                                            color: Colors.black26))
                                    : Image.network(a.image!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            Container(
                                                color:
                                                    const Color(0xFFF1ECEE))),
                              ),
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 8, 10, 8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(a.title,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 13, height: 1.35)),
                                      if (a.dateLabel.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(a.dateLabel,
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey.shade600)),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

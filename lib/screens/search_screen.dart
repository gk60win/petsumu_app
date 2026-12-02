import 'package:flutter/material.dart';

import '../ads/ads_service.dart';
import '../config.dart';
import '../data/prefectures.dart';
import '../models/fudo.dart';
import '../services/fudo_api.dart';
import '../services/links.dart';
import '../widgets/fudo_card.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.api});
  final FudoApi? api;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final FudoApi _api = widget.api ?? FudoApi();
  final _keyword = TextEditingController();
  final _scroll = ScrollController();

  String? _kind; // null=すべて
  String? _pref;
  int? _minRent;
  int? _maxRent;

  final List<Fudo> _items = [];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;

  static const _minOptions = [null, 30000, 50000, 70000, 100000, 150000];
  static const _maxOptions = [null, 50000, 70000, 100000, 150000, 200000, 300000];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) {
        _loadMore();
      }
    });
    _reload();
  }

  @override
  void dispose() {
    _keyword.dispose();
    _scroll.dispose();
    super.dispose();
  }

  FudoQuery get _query => FudoQuery(
        search: _keyword.text,
        kind: _kind,
        pref: _pref,
        minRent: _kind == 'rent' ? _minRent : null,
        maxRent: _kind == 'rent' ? _maxRent : null,
      );

  Future<void> _reload() async {
    setState(() {
      _items.clear();
      _page = 1;
      _hasMore = true;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final got = await _api.list(_query, page: _page);
      if (!mounted) return;
      setState(() {
        _items.addAll(got.where((f) => !_items.any((e) => e.id == f.id)));
        _page++;
        _hasMore = got.length >= AppConfig.perPage;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _yenLabel(int? v, String none) =>
      v == null ? none : '${v ~/ 10000}万円';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ペトスム', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'site':
                  openExternal(context, AppConfig.siteUrl);
                case 'contact':
                  openExternal(context, AppConfig.contactUrl);
                case 'privacy':
                  openExternal(context, AppConfig.privacyPolicyUrl);
                case 'ads':
                  AdsService.instance.showPrivacyOptions();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'site', child: Text('ペトスムのサイトを開く')),
              const PopupMenuItem(value: 'contact', child: Text('お問い合わせ')),
              const PopupMenuItem(value: 'privacy', child: Text('プライバシーポリシー')),
              // 同意が必要な地域（EEA・英国など）だけ表示
              if (AdsService.instance.privacyOptionsRequired.value)
                const PopupMenuItem(value: 'ads', child: Text('広告の設定')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _filters()),
            if (_items.isEmpty && !_loading && _error == null)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('条件に合う物件が見つかりませんでした')),
              ),
            SliverList.builder(
              itemCount: _items.length,
              itemBuilder: (context, i) => FudoCard(
                fudo: _items[i],
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DetailScreen(fudo: _items[i], api: _api))),
              ),
            ),
            SliverToBoxAdapter(child: _footer()),
          ],
        ),
      ),
    );
  }

  Widget _footer() {
    if (_loading) {
      return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          OutlinedButton(
              onPressed: () {
                setState(() => _error = null);
                _loadMore();
              },
              child: const Text('再読み込み')),
        ]),
      );
    }
    return const SizedBox(height: 24);
  }

  Widget _filters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      margin: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _keyword,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _reload(),
            decoration: InputDecoration(
              hintText: '地名・駅名・キーワード',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward), onPressed: _reload),
            ),
          ),
          const SizedBox(height: 10),
          SegmentedButton<String?>(
            segments: const [
              ButtonSegment(value: null, label: Text('すべて')),
              ButtonSegment(value: 'rent', label: Text('賃貸')),
              ButtonSegment(value: 'sale', label: Text('売買')),
            ],
            selected: {_kind},
            showSelectedIcon: false,
            onSelectionChanged: (s) {
              setState(() => _kind = s.first);
              _reload();
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String?>(
            initialValue: _pref,
            isExpanded: true,
            decoration: const InputDecoration(labelText: '都道府県'),
            items: [
              const DropdownMenuItem(value: null, child: Text('全国')),
              for (final e in prefectures.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) {
              setState(() => _pref = v);
              _reload();
            },
          ),
          if (_kind == 'rent') ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: _minRent,
                  decoration: const InputDecoration(labelText: '賃料 下限'),
                  items: [
                    for (final v in _minOptions)
                      DropdownMenuItem(value: v, child: Text(_yenLabel(v, '下限なし'))),
                  ],
                  onChanged: (v) {
                    setState(() => _minRent = v);
                    _reload();
                  },
                ),
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8), child: Text('〜')),
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: _maxRent,
                  decoration: const InputDecoration(labelText: '賃料 上限'),
                  items: [
                    for (final v in _maxOptions)
                      DropdownMenuItem(value: v, child: Text(_yenLabel(v, '上限なし'))),
                  ],
                  onChanged: (v) {
                    setState(() => _maxRent = v);
                    _reload();
                  },
                ),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

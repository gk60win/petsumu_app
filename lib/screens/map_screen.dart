import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/fudo.dart';
import '../services/fudo_api.dart';
import '../theme.dart';
import '../widgets/fudo_card.dart';
import 'detail_screen.dart';

/// 地図検索。座標のある物件を地図上に賃料ラベルで表示する。
/// 現在地は使わない（位置情報の権限・申告を増やさないため）。
/// 初期位置は掲載の中心である東大阪市。
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _center = LatLng(34.6794, 135.6009); // 東大阪市
  final _api = FudoApi();
  final _mapController = MapController();

  List<Fudo> _items = const [];
  bool _loading = true;
  String? _error;
  String? _kind; // null=すべて, rent, sale
  Fudo? _selected;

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
      // 座標あり物件を最大4ページ（200件）まで取得する
      final all = <Fudo>[];
      for (var page = 1; page <= 4; page++) {
        final items = await _api.listGeo(page: page);
        all.addAll(items);
        if (items.length < 50) break;
      }
      final withGeo =
          all.where((f) => f.lat != null && f.lng != null).toList();
      if (mounted) setState(() => _items = withGeo);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Fudo> get _visible => _kind == null
      ? _items
      : _items.where((f) => f.spec.kind == _kind).toList();

  String _priceShort(Fudo f) {
    final p = f.spec.price;
    if (p == null || p <= 0) return '?';
    if (f.isRent) {
      final man = p / 10000;
      return '${man % 1 == 0 ? man.toInt() : man.toStringAsFixed(1)}万';
    }
    final man = p / 10000;
    return '${man.round()}万';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('地図でさがす')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 12,
              minZoom: 5,
              maxZoom: 18,
              onTap: (_, __) => setState(() => _selected = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'jp.pet_sumu.app',
              ),
              MarkerLayer(
                markers: [
                  for (final f in _visible)
                    Marker(
                      point: LatLng(f.lat!, f.lng!),
                      width: 64,
                      height: 30,
                      child: GestureDetector(
                        onTap: () => setState(() => _selected = f),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _selected?.id == f.id
                                ? brandPink
                                : Colors.white,
                            border: Border.all(color: brandPink),
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 3)
                            ],
                          ),
                          child: Text(
                            _priceShort(f),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _selected?.id == f.id
                                  ? Colors.white
                                  : brandPink,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          // 賃貸/売買フィルターと件数
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Row(
              children: [
                for (final (label, value) in [
                  ('すべて', null),
                  ('賃貸', 'rent'),
                  ('売買', 'sale'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _kind == value,
                      onSelected: (_) => setState(() {
                        _kind = value;
                        _selected = null;
                      }),
                    ),
                  ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text('${_visible.length}件',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!),
                    const SizedBox(height: 8),
                    FilledButton(onPressed: _load, child: const Text('再読み込み')),
                  ]),
                ),
              ),
            ),
          // 選択物件カード
          if (_selected != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 18,
              child: FudoCard(
                fudo: _selected!,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        DetailScreen(fudo: _selected!, api: _api))),
              ),
            ),
          const Positioned(
            right: 6,
            bottom: 2,
            child: Text('© OpenStreetMap contributors',
                style: TextStyle(fontSize: 10, color: Colors.black54)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: '東大阪へ戻る',
        onPressed: () => _mapController.move(_center, 12),
        child: const Icon(Icons.my_location),
      ),
    );
  }
}

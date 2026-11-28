import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/fudo.dart';

/// お気に入りを端末内だけに保存する（サーバーには送らない）
class FavoritesService extends ChangeNotifier {
  FavoritesService._();
  static final FavoritesService instance = FavoritesService._();

  static const _key = 'favorites_v2';
  SharedPreferences? _prefs;
  final List<Fudo> _items = [];

  List<Fudo> get items => List.unmodifiable(_items);
  bool contains(int id) => _items.any((f) => f.id == id);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getStringList(_key) ?? const [];
    _items
      ..clear()
      ..addAll(raw.map((s) {
        try {
          return Fudo.fromJson(Map<String, dynamic>.from(jsonDecode(s)));
        } catch (_) {
          return null;
        }
      }).whereType<Fudo>());
  }

  Future<void> toggle(Fudo f) async {
    if (contains(f.id)) {
      _items.removeWhere((e) => e.id == f.id);
    } else {
      _items.insert(0, f);
    }
    notifyListeners();
    await _prefs?.setStringList(
        _key, _items.map((e) => jsonEncode(e.toJson())).toList());
  }
}

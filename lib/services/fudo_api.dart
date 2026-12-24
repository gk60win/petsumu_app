import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/fudo.dart';

/// 検索条件（APIの引数にそのまま対応）
class FudoQuery {
  final String? search;
  final String? kind; // 'rent' | 'sale' | null(すべて)
  final String? pref; // 都道府県コード '01'〜'47'
  final int? minRent;
  final int? maxRent;

  const FudoQuery({this.search, this.kind, this.pref, this.minRent, this.maxRent});

  Map<String, String> toParams(int page) => {
        'page': '$page',
        'per_page': '${AppConfig.perPage}',
        if (search != null && search!.trim().isNotEmpty) 'search': search!.trim(),
        if (kind != null) 'kind': kind!,
        if (pref != null) 'pref': pref!,
        if (minRent != null) 'min_rent': '$minRent',
        if (maxRent != null) 'max_rent': '$maxRent',
      };
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class FudoApi {
  FudoApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _timeout = Duration(seconds: 20);
  static const _headers = {'Accept': 'application/json'};

  Future<List<Fudo>> list(FudoQuery q, {int page = 1}) async {
    final uri = Uri.parse('${AppConfig.apiBase}/fudo')
        .replace(queryParameters: q.toParams(page));
    final res = await _get(uri);
    // WordPressはページ範囲外だと400を返すことがあるので「これ以上なし」として扱う
    if (res.statusCode == 400 && page > 1) return const [];
    _check(res);
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (body is! List) throw ApiException('物件データの形式が想定と違います');
    return body
        .whereType<Map>()
        .map((e) => Fudo.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// 地図検索用。座標のある物件を新しい順に取得する（1ページ最大50件）。
  Future<List<Fudo>> listGeo({int page = 1}) async {
    final uri = Uri.parse('${AppConfig.apiBase}/fudo').replace(
        queryParameters: {'has_geo': 'true', 'per_page': '50', 'page': '$page'});
    final res = await _get(uri);
    if (res.statusCode == 400 && page > 1) return const [];
    _check(res);
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (body is! List) throw ApiException('物件データの形式が想定と違います');
    return body
        .whereType<Map>()
        .map((e) => Fudo.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Fudo> detail(int id) async {
    final res = await _get(Uri.parse('${AppConfig.apiBase}/fudo/$id'));
    _check(res);
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (body is! Map) throw ApiException('物件データの形式が想定と違います');
    return Fudo.fromJson(Map<String, dynamic>.from(body));
  }

  /// アプリ内お問い合わせ。成功時は true。
  /// 項目名はサイト側プラグインの受け取り名と合わせる必要があります（README参照）。
  Future<bool> sendInquiry({
    required int fudoId,
    required String fudoTitle,
    required String name,
    required String email,
    required String tel,
    required String message,
  }) async {
    final res = await _client
        .post(
          Uri.parse('${AppConfig.apiBase}/inquiry'),
          headers: {..._headers, 'Content-Type': 'application/json'},
          body: jsonEncode({
            'fudo_id': fudoId,
            'post_id': fudoId,
            'fudo_title': fudoTitle,
            'name': name,
            'email': email,
            'tel': tel,
            'message': message,
            'source': 'app',
          }),
        )
        .timeout(_timeout);
    if (res.statusCode < 200 || res.statusCode >= 300) return false;
    try {
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (body is Map && body['success'] == false) return false;
    } catch (_) {
      // 本文がJSONでなくても2xxなら受付済みとみなす
    }
    return true;
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client.get(uri, headers: _headers).timeout(_timeout);
    } catch (_) {
      throw ApiException('通信できませんでした。電波の良い場所でもう一度お試しください。');
    }
  }

  void _check(http.Response res) {
    if (res.statusCode == 404) throw ApiException('この物件は掲載が終了しました');
    if (res.statusCode != 200) {
      throw ApiException('サーバーでエラーが起きました（${res.statusCode}）');
    }
  }
}

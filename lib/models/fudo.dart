/// pet-sumu.jp の /wp-json/petsumu-app/v1/fudo が返す物件データ。
class Fudo {
  final int id;
  final String title;
  final String link;
  final DateTime? date;
  final String excerpt;
  final String? thumbnail;
  final List<String> images;
  final double? lat;
  final double? lng;
  final FudoSpec spec;

  /// 詳細API（/fudo/{id}）でのみ返る本文
  final String? contentText;

  const Fudo({
    required this.id,
    required this.title,
    required this.link,
    required this.date,
    required this.excerpt,
    required this.thumbnail,
    required this.images,
    required this.lat,
    required this.lng,
    required this.spec,
    this.contentText,
  });

  bool get isRent => spec.kind == 'rent';

  factory Fudo.fromJson(Map<String, dynamic> j) {
    final geo = j['geo'];
    return Fudo(
      id: _toInt(j['id']) ?? 0,
      title: _str(j['title']) ?? '',
      link: _str(j['link']) ?? '',
      date: DateTime.tryParse(_str(j['date']) ?? ''),
      excerpt: _str(j['excerpt']) ?? '',
      thumbnail: _str(j['thumbnail']),
      images: (j['images'] is List)
          ? (j['images'] as List).whereType<String>().toList()
          : const [],
      lat: geo is Map ? _toDouble(geo['lat']) : null,
      lng: geo is Map ? _toDouble(geo['lng']) : null,
      spec: FudoSpec.fromJson(
          j['spec'] is Map ? Map<String, dynamic>.from(j['spec']) : const {}),
      contentText: _str(j['content_text']),
    );
  }

  /// お気に入り保存用（一覧に必要な分だけ）
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'link': link,
        'date': date?.toIso8601String(),
        'excerpt': excerpt,
        'thumbnail': thumbnail,
        'images': images,
        'geo': {'lat': lat, 'lng': lng},
        'spec': spec.raw,
      };
}

class FudoSpec {
  final Map<String, dynamic> raw;
  const FudoSpec(this.raw);

  factory FudoSpec.fromJson(Map<String, dynamic> j) => FudoSpec(j);

  String? get kind => _str(raw['kind']);
  String? get shubetsu => _str(raw['shubetsu_label']);
  int? get price => _toInt(raw['price']);
  String? get priceLabel => _str(raw['price_label']);
  String? get madori => _str(raw['madori']);
  double? get menseki => _toDouble(raw['menseki']);
  String? get chikunen => _str(raw['chikunen']);
  String? get kozo => _str(raw['kozo']);
  String? get kaisu => _str(raw['kaisu']);
  String? get muki => _str(raw['muki']);
  String? get chushajo => _str(raw['chushajo']);
  String? get nyukyo => _str(raw['nyukyo']);
  String? get shuhen => _str(raw['shuhen']);
  String? get bukkenNo => _str(raw['bukken_no']);
  String? get status => _str(raw['status']);
  String? get prefCode => _str(raw['pref_code']);
  int? get kyoekihi => _toInt(raw['kyoekihi']);
  num? get shikikin => _toNum(raw['shikikin']);
  num? get reikin => _toNum(raw['reikin']);

  /// サイト側で「桂町５丁目桂町５丁目」のように同じ文字列が2回続くことがあるので1回にする
  String? get address {
    final a = _str(raw['address'])?.trim();
    if (a == null || a.isEmpty) return null;
    if (a.length.isEven) {
      final half = a.length ~/ 2;
      if (a.substring(0, half) == a.substring(half)) return a.substring(0, half);
    }
    return a;
  }

  /// 「5585駅 徒歩27分」のように駅名がコードのままの場合はコードを外す
  String? get station {
    final s = _str(raw['station'])?.trim();
    if (s == null || s.isEmpty) return null;
    final cleaned = s.replaceFirst(RegExp(r'^\d+駅\s*'), '駅');
    return cleaned == '駅' ? null : cleaned;
  }

  String? get mensekiLabel {
    final m = menseki;
    if (m == null || m <= 0) return null;
    return '${m.toStringAsFixed(m.truncateToDouble() == m ? 0 : 2)}㎡';
  }

  /// 敷金・礼金は「月数」または「金額」で入っている
  static String? monthsOrYen(num? v) {
    if (v == null) return null;
    if (v == 0) return 'なし';
    if (v < 100) return '${v % 1 == 0 ? v.toInt() : v}ヶ月';
    return '${_yen(v.toInt())}円';
  }
}

String _yen(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

String formatYen(int v) => '${_yen(v)}円';

String? _str(dynamic v) {
  if (v == null) return null;
  final s = v.toString();
  return s.isEmpty ? null : s;
}

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double? _toDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

num? _toNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  return num.tryParse(v.toString());
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:petsumu_app/models/fudo.dart';
import 'package:petsumu_app/services/fudo_api.dart';

// pet-sumu.jp/wp-json/petsumu-app/v1/fudo の実際の形（2026-11-28時点）を縮めたもの
const sample = {
  'id': 17284,
  'title': '桂町５丁目貸家 3LDK（12階）｜八尾市桂町のペット相談可賃貸',
  'link': 'https://pet-sumu.jp/fudo/17284',
  'date': '2026-11-27T18:04:48+09:00',
  'excerpt': 'ペットの飼育の際敷金1ヶ月アップとなります',
  'thumbnail': 'https://example.invalid/1.jpg',
  'images': ['https://example.invalid/1.jpg', 'https://example.invalid/2.jpg'],
  'geo': {'lat': 34.64458, 'lng': 135.614596},
  'spec': {
    'kind': 'rent',
    'shubetsu_label': '賃貸一戸建',
    'price': 150000,
    'price_label': '150,000円',
    'kyoekihi': null,
    'shikikin': 1,
    'reikin': 1,
    'madori': 'LDK 18.3帖 /洋室 6.3帖',
    'menseki': 114.1,
    'chikunen': '2026/09',
    'address': '桂町５丁目桂町５丁目',
    'pref_code': '27',
    'station': '5585駅 徒歩27分',
    'status': '空有',
  },
};

void main() {
  test('物件JSONを読み込める', () {
    final f = Fudo.fromJson(Map<String, dynamic>.from(sample));
    expect(f.id, 17284);
    expect(f.isRent, isTrue);
    expect(f.images.length, 2);
    expect(f.lat, closeTo(34.64, 0.01));
    expect(f.spec.priceLabel, '150,000円');
    expect(f.spec.address, '桂町５丁目');
    expect(f.spec.station, '駅徒歩27分');
    expect(f.spec.mensekiLabel, '114.10㎡');
    expect(FudoSpec.monthsOrYen(f.spec.shikikin), '1ヶ月');
    expect(FudoSpec.monthsOrYen(100000), '100,000円');
  });

  test('お気に入り保存用JSONから復元できる', () {
    final f = Fudo.fromJson(Map<String, dynamic>.from(sample));
    final back = Fudo.fromJson(jsonDecode(jsonEncode(f.toJson())));
    expect(back.id, f.id);
    expect(back.spec.priceLabel, f.spec.priceLabel);
  });

  test('一覧APIに検索条件を渡す', () async {
    late Uri called;
    final api = FudoApi(
        client: MockClient((req) async {
      called = req.url;
      return http.Response(jsonEncode([sample]), 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    }));
    final list = await api.list(
        const FudoQuery(kind: 'rent', pref: '27', maxRent: 100000),
        page: 2);
    expect(list.single.id, 17284);
    expect(called.path, '/wp-json/petsumu-app/v1/fudo');
    expect(called.queryParameters['kind'], 'rent');
    expect(called.queryParameters['pref'], '27');
    expect(called.queryParameters['max_rent'], '100000');
    expect(called.queryParameters['page'], '2');
  });

  test('お問い合わせが失敗したら false', () async {
    final api = FudoApi(
        client: MockClient((_) async => http.Response('{"success":false}', 400)));
    final ok = await api.sendInquiry(
        fudoId: 1, fudoTitle: 't', name: 'n', email: 'a@b.jp', tel: '', message: 'm');
    expect(ok, isFalse);
  });
}

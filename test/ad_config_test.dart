import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petsumu_app/ads/ad_config.dart';
import 'package:petsumu_app/main.dart';
import 'package:petsumu_app/services/favorites_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('デバッグ版ではGoogleのテスト用広告IDだけを使う', () {
    expect(AdConfig.bannerUnitId, startsWith('ca-app-pub-3940256099942544/'));
    expect(AdConfig.rectUnitId, startsWith('ca-app-pub-3940256099942544/'));
  });

  testWidgets('広告SDKの準備前はホーム画面が広告なしで表示される', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await FavoritesService.instance.init();
    await tester.pumpWidget(const PetsumuApp());
    expect(find.text('さがす'), findsOneWidget);
    expect(find.text('お気に入り'), findsOneWidget);
  });
}

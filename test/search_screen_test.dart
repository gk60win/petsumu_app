import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:petsumu_app/screens/search_screen.dart';
import 'package:petsumu_app/services/favorites_service.dart';
import 'package:petsumu_app/services/fudo_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fudo_test.dart' show sample;

void main() {
  testWidgets('検索画面に物件が並ぶ', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await FavoritesService.instance.init();
    final api = FudoApi(
        client: MockClient((_) async => http.Response(
            jsonEncode([sample]), 200,
            headers: {'content-type': 'application/json; charset=utf-8'})));
    await tester.pumpWidget(MaterialApp(home: SearchScreen(api: api)));
    await tester.pump();
    await tester.pump();
    expect(find.text('150,000円'), findsOneWidget);
    expect(find.text('賃貸'), findsWidgets);

    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();
    expect(FavoritesService.instance.contains(17284), isTrue);
  });
}

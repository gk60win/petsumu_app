import 'package:flutter/foundation.dart';

/// AdMob の広告ユニットID。
///
/// 本番IDはビルド時に `--dart-define` で渡す（Codemagic の環境変数）:
///   ADMOB_BANNER_ANDROID / ADMOB_BANNER_IOS          … 画面下の帯広告
///   ADMOB_RECT_ANDROID   / ADMOB_RECT_IOS            … 物件詳細の中の広告
///
/// - デバッグ・プロファイル版：Google公式のテスト用IDで表示（本番IDは使わない）
/// - リリース版：本番IDが渡されていない広告枠は表示しない
class AdConfig {
  AdConfig._();

  static const _bannerAndroid = String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const _bannerIos = String.fromEnvironment('ADMOB_BANNER_IOS');
  static const _rectAndroid = String.fromEnvironment('ADMOB_RECT_ANDROID');
  static const _rectIos = String.fromEnvironment('ADMOB_RECT_IOS');

  // https://developers.google.com/admob/android/test-ads / ios/test-ads
  static const _testBannerAndroid = 'ca-app-pub-3940256099942544/9214589741';
  static const _testBannerIos = 'ca-app-pub-3940256099942544/2435281174';
  static const _testRectAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const _testRectIos = 'ca-app-pub-3940256099942544/2934735716';

  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;
  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  /// 広告を出せるプラットフォームか（Web・デスクトップ・テストでは出さない）
  static bool get supported => !kIsWeb && (_isAndroid || _isIos);

  static String? _pick(String android, String ios, String testAndroid,
      String testIos) {
    if (!supported) return null;
    if (!kReleaseMode) return _isAndroid ? testAndroid : testIos;
    final id = _isAndroid ? android : ios;
    return id.isEmpty ? null : id;
  }

  /// 画面下に固定する帯広告（アンカー型アダプティブバナー）
  static String? get bannerUnitId =>
      _pick(_bannerAndroid, _bannerIos, _testBannerAndroid, _testBannerIos);

  /// 物件詳細の本文中に入れる広告（300x250）
  static String? get rectUnitId =>
      _pick(_rectAndroid, _rectIos, _testRectAndroid, _testRectIos);

  /// どれか1枠でも出せるか
  static bool get anyEnabled => bannerUnitId != null || rectUnitId != null;
}

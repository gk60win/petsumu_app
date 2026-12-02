import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// 同意取得（UMP：EEA・英国などで必要）と Mobile Ads SDK の初期化。
///
/// 起動を遅らせないよう `runApp` の後に待たずに呼ぶ。
/// 広告を出してよい状態になったら [ready] が true になり、広告枠が読み込みを始める。
class AdsService {
  AdsService._();
  static final instance = AdsService._();

  final ValueNotifier<bool> ready = ValueNotifier(false);
  final ValueNotifier<bool> privacyOptionsRequired = ValueNotifier(false);
  bool _started = false;

  Future<void> init() async {
    if (_started || !AdConfig.anyEnabled) return;
    _started = true;
    try {
      await _updateConsentInfo();
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
      await _refreshPrivacyOptions();
    } catch (e) {
      debugPrint('広告の同意確認に失敗: $e');
    }
    await _startIfAllowed();
  }

  /// 「広告の設定」から同意を見直す（必要な地域のみメニューに出す）
  Future<void> showPrivacyOptions() async {
    await ConsentForm.showPrivacyOptionsForm((_) {});
    await _refreshPrivacyOptions();
    await _startIfAllowed();
  }

  Future<void> _updateConsentInfo() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => done.complete(),
      (error) {
        debugPrint('広告の同意情報を取得できません: ${error.message}');
        done.complete();
      },
    );
    return done.future;
  }

  Future<void> _refreshPrivacyOptions() async {
    final status =
        await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
    privacyOptionsRequired.value =
        status == PrivacyOptionsRequirementStatus.required;
  }

  Future<void> _startIfAllowed() async {
    if (ready.value) return;
    try {
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.initialize();
      ready.value = true;
    } catch (e) {
      debugPrint('広告SDKの初期化に失敗: $e');
    }
  }
}

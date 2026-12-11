import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config.dart';

/// 画面下部（ナビゲーションバーの上）に常設表示する AdMob バナー広告。
///
/// アンカー型アダプティブバナーを使うため、表示幅に応じた高さになる。
/// 読み込みが終わるまで、また読み込みに失敗した場合は高さ 0 で
/// 何も表示しない（レイアウトが崩れないようにするため）。
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 画面幅が必要なので、初回の依存関係解決後に一度だけ読み込む。
    if (_loadStarted) return;
    _loadStarted = true;
    _loadAd();
  }

  Future<void> _loadAd() async {
    try {
      await _loadAdInternal();
    } catch (_) {
      // 広告SDKが使えない環境ではバナーを出さない（高さ 0 のまま）。
      _isLoaded = false;
    }
  }

  Future<void> _loadAdInternal() async {
    final width = MediaQuery.sizeOf(context).width.truncate();
    final adSize =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (adSize == null || !mounted) return;

    final ad = BannerAd(
      adUnitId: AppConfig.admobBannerUnitId,
      size: adSize,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          // 失敗時はバナーを出さない（高さ 0 のまま）。
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _bannerAd = null;
            _isLoaded = false;
          });
        },
      ),
    );
    _bannerAd = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _bannerAd;
    if (!_isLoaded || ad == null) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ads_service.dart';

/// 画面下に固定する帯広告。広告を出せない時は高さ0。
class BottomBannerAd extends StatelessWidget {
  const BottomBannerAd({super.key});

  @override
  Widget build(BuildContext context) {
    final id = AdConfig.bannerUnitId;
    if (id == null) return const SizedBox.shrink();
    return _AdSlot(unitId: id, inline: false);
  }
}

/// 物件詳細などの本文中に入れる広告（300x250）。広告を出せない時は高さ0。
class InlineRectAd extends StatelessWidget {
  const InlineRectAd({super.key});

  @override
  Widget build(BuildContext context) {
    final id = AdConfig.rectUnitId;
    if (id == null) return const SizedBox.shrink();
    return _AdSlot(unitId: id, inline: true);
  }
}

class _AdSlot extends StatefulWidget {
  const _AdSlot({required this.unitId, required this.inline});
  final String unitId;
  final bool inline;

  @override
  State<_AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends State<_AdSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    AdsService.instance.ready.addListener(_onReady);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _onReady();
  }

  void _onReady() {
    if (_requested || !AdsService.instance.ready.value || !mounted) return;
    _requested = true;
    _load();
  }

  Future<void> _load() async {
    final AdSize size;
    if (widget.inline) {
      size = AdSize.mediumRectangle;
    } else {
      final width = MediaQuery.sizeOf(context).width.truncate();
      final adaptive = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
      if (!mounted || adaptive == null) return;
      size = adaptive;
    }
    final ad = BannerAd(
      adUnitId: widget.unitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('広告を読み込めません: ${error.message}');
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    setState(() => _ad = ad);
    await ad.load();
  }

  @override
  void dispose() {
    AdsService.instance.ready.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    final box = SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
    if (widget.inline) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(children: [
          Text('広告',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Center(child: box),
        ]),
      );
    }
    return ColoredBox(color: Colors.white, child: Center(child: box));
  }
}

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ad_config.dart';
import '../theme.dart';

/// Banner **after** the session only. Never blocks UI if AdMob has no fill.
class EndBannerAd extends StatefulWidget {
  const EndBannerAd({super.key});

  @override
  State<EndBannerAd> createState() => _EndBannerAdState();
}

class _EndBannerAdState extends State<EndBannerAd> {
  BannerAd? _ad;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    if (!AdConfig.adsEnabled) return;
    _ad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdConfig.androidBannerId,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _ready = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _ad = null;
        },
      ),
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _ad == null) {
      return const SizedBox(height: 4);
    }
    return ColoredBox(
      color: HgColors.cream,
      child: SizedBox(
        width: _ad!.size.width.toDouble(),
        height: _ad!.size.height.toDouble(),
        child: AdWidget(ad: _ad!),
      ),
    );
  }
}

import 'package:flutter/foundation.dart';

// AdMob identifiers are public app configuration, not authentication secrets.
// Keep Android and iOS units separate, including Google's development units.
String routeBannerUnitFor(TargetPlatform platform, {required bool testAds}) {
  return switch (platform) {
    TargetPlatform.android => testAds
        ? 'ca-app-pub-3940256099942544/6300978111'
        : 'ca-app-pub-2972438035188576/7954049505',
    TargetPlatform.iOS => testAds
        ? 'ca-app-pub-3940256099942544/2435281174'
        : 'ca-app-pub-2972438035188576/8245338328',
    _ => throw UnsupportedError('Mobile ads require Android or iOS'),
  };
}

String routeRewardUnitFor(TargetPlatform platform, {required bool testAds}) {
  return switch (platform) {
    TargetPlatform.android => testAds
        ? 'ca-app-pub-3940256099942544/5224354917'
        : 'ca-app-pub-2972438035188576/6449396140',
    TargetPlatform.iOS => testAds
        ? 'ca-app-pub-3940256099942544/1712485313'
        : 'ca-app-pub-2972438035188576/1711186739',
    _ => throw UnsupportedError('Mobile ads require Android or iOS'),
  };
}

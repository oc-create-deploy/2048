import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_2048/route_ad_units.dart';

void main() {
  test('production units stay with their Android or iOS app', () {
    expect(routeBannerUnitFor(TargetPlatform.android, testAds: false),
        'ca-app-pub-2972438035188576/7954049505');
    expect(routeRewardUnitFor(TargetPlatform.android, testAds: false),
        'ca-app-pub-2972438035188576/6449396140');
    expect(routeBannerUnitFor(TargetPlatform.iOS, testAds: false),
        'ca-app-pub-2972438035188576/8245338328');
    expect(routeRewardUnitFor(TargetPlatform.iOS, testAds: false),
        'ca-app-pub-2972438035188576/1711186739');
  });
  test('development units never use live publisher inventory', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      expect(routeBannerUnitFor(platform, testAds: true),
          startsWith('ca-app-pub-3940256099942544/'));
      expect(routeRewardUnitFor(platform, testAds: true),
          startsWith('ca-app-pub-3940256099942544/'));
    }
    expect(() => routeBannerUnitFor(TargetPlatform.linux, testAds: false),
        throwsUnsupportedError);
  });
}

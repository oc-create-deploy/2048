import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'route_ads.dart';

const routeRewardUnit = 'ca-app-pub-2972438035188576/1711186739';
const routeTestRewardUnit = 'ca-app-pub-3940256099942544/1712485313';

/// One earned SDK reward authorizes one requested action. Dismissal alone never does.
class RouteRewards {
  static final instance = RouteRewards();
  RewardedAd? _cached;
  Future<RewardedAd?>? _loading;
  bool _showing = false;
  DateTime? _loadedAt;
  RouteRewards() {
    RouteAds.instance.addListener(_permissionChanged);
  }
  void _permissionChanged() {
    if (!RouteAds.instance.ready) {
      _cached?.dispose();
      _cached = null;
    }
  }

  Future<RewardedAd?> _load() async {
    if (!RouteAds.instance.ready || !RouteAds.instance.supported) return null;
    if (_cached != null &&
        DateTime.now().difference(_loadedAt!).inMinutes < 45) {
      return _cached;
    }
    _cached?.dispose();
    _cached = null;
    if (_loading != null) return _loading!;
    final done = Completer<RewardedAd?>();
    _loading = done.future;
    bool expired = false;
    final timeout = Timer(const Duration(seconds: 15), () {
      expired = true;
      if (!done.isCompleted) done.complete(null);
    });
    try {
      unawaited(RewardedAd.load(
          adUnitId: routeTestAds || kDebugMode
              ? routeTestRewardUnit
              : routeRewardUnit,
          request: const AdRequest(nonPersonalizedAds: true),
          rewardedAdLoadCallback: RewardedAdLoadCallback(
            onAdLoaded: (ad) {
              if (expired || !RouteAds.instance.ready) {
                ad.dispose();
                if (!done.isCompleted) done.complete(null);
                return;
              }
              _cached = ad;
              _loadedAt = DateTime.now();
              if (!done.isCompleted) done.complete(ad);
            },
            onAdFailedToLoad: (_) {
              if (!done.isCompleted) done.complete(null);
            },
          )).catchError((Object error) {
        if (!done.isCompleted) done.complete(null);
      }));
      return await done.future;
    } catch (_) {
      return null;
    } finally {
      timeout.cancel();
      _loading = null;
    }
  }

  Future<bool> watch() async {
    if (_showing) return false;
    _showing = true;
    RewardedAd? ad;
    try {
      ad = await _load();
      if (ad == null || !RouteAds.instance.ready) return false;
      _cached = null;
      final done = Completer<bool>();
      var earned = false;
      ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          if (!done.isCompleted) done.complete(earned);
        },
        onAdFailedToShowFullScreenContent: (a, _) {
          a.dispose();
          if (!done.isCompleted) done.complete(false);
        },
      );
      await ad.show(onUserEarnedReward: (_, reward) {
        earned = true;
      });
      return await done.future;
    } catch (_) {
      ad?.dispose();
      return false;
    } finally {
      _showing = false;
    }
  }
}

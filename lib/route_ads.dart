import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// Public publisher identifiers, supplied for this iOS app. Never use iOS IDs on Android.
const routeAdMobAppId = 'ca-app-pub-2972438035188576~7380968317';
const routeBannerUnitId = 'ca-app-pub-2972438035188576/8245338328';
const routeTestBannerUnitId = 'ca-app-pub-3940256099942544/2435281174';
const routeTestAds =
    bool.fromEnvironment('MERGE_TEST_ADS', defaultValue: false);

class RouteAds extends ChangeNotifier {
  static final instance = RouteAds();
  bool requested = false, ready = false, privacyRequired = false;
  Future<void>? _sdk;
  bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  String get bannerUnit =>
      routeTestAds || kDebugMode ? routeTestBannerUnitId : routeBannerUnitId;
  void initialize() {
    if (!supported || requested) return;
    requested = true;
    try {
      ConsentInformation.instance
          .requestConsentInfoUpdate(ConsentRequestParameters(), () {
        unawaited(_gather());
      }, (_) {
        unawaited(_permission());
      });
    } catch (_) {
      ready = false;
      notifyListeners();
    }
  }

  Future<void> _gather() async {
    try {
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
    } catch (_) {}
    await _permission();
  }

  Future<void> _permission() async {
    try {
      privacyRequired = await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      final allowed = await ConsentInformation.instance.canRequestAds();
      if (allowed) {
        _sdk ??= _initializeSdk();
        await _sdk;
      }
      ready = allowed;
    } catch (_) {
      ready = false;
      _sdk = null;
    }
    notifyListeners();
  }

  Future<void> _initializeSdk() async {
    await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.g));
    await MobileAds.instance.initialize();
  }

  Future<void> privacyChoices() async {
    if (!supported || !privacyRequired) return;
    ready = false;
    notifyListeners();
    try {
      await ConsentForm.showPrivacyOptionsForm((_) {});
    } catch (_) {}
    await _permission();
  }
}

class RouteBanner extends StatefulWidget {
  final bool visible;
  const RouteBanner({super.key, this.visible = true});
  @override
  State<RouteBanner> createState() => _RouteBannerState();
}

class _RouteBannerState extends State<RouteBanner> with WidgetsBindingObserver {
  BannerAd? banner;
  AdSize? size;
  bool loaded = false, loading = false;
  int? width;
  int generation = 0, failures = 0;
  Timer? retry;
  final ads = RouteAds.instance;
  @override
  void initState() {
    super.initState();
    ads.addListener(changed);
    WidgetsBinding.instance.addObserver(this);
  }

  void changed() {
    if (!mounted) return;
    if (!ads.ready) {
      drop();
    } else {
      load();
    }
    setState(() {});
  }

  void drop() {
    generation++;
    retry?.cancel();
    banner?.dispose();
    banner = null;
    loaded = false;
    loading = false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = MediaQuery.sizeOf(context).width.clamp(0, 460).floor();
    if (next != width) {
      drop();
      width = next;
      load();
    }
  }

  @override
  void didUpdateWidget(RouteBanner old) {
    super.didUpdateWidget(old);
    if (!widget.visible) {
      drop();
    } else if (!old.visible) {
      load();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      failures = 0;
      load();
    }
  }

  Future<void> load() async {
    if (!mounted ||
        !widget.visible ||
        !ads.supported ||
        !ads.ready ||
        loading ||
        loaded ||
        width == null ||
        width! < 320) {
      return;
    }
    loading = true;
    final request = ++generation;
    try {
      // Compact screens keep a 50dp strip; larger screens use Google's current adaptive API.
      final selectedSize = MediaQuery.sizeOf(context).height < 700
          ? AdSize.banner
          : await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width!);
      if (!mounted || request != generation || !widget.visible) {
        return;
      }
      if (selectedSize == null) {
        loading = false;
        return;
      }
      size = selectedSize;
      final candidate = BannerAd(
          adUnitId: ads.bannerUnit,
          size: selectedSize,
          request: const AdRequest(nonPersonalizedAds: true),
          listener: BannerAdListener(
            onAdLoaded: (ad) {
              if (!mounted || request != generation || !widget.visible) {
                ad.dispose();
                return;
              }
              setState(() {
                banner = ad as BannerAd;
                loaded = true;
                loading = false;
                failures = 0;
              });
            },
            onAdFailedToLoad: (ad, error) {
              ad.dispose();
              if (!mounted || request != generation) return;
              setState(() {
                banner = null;
                loaded = false;
                loading = false;
              });
              if (failures++ < 3) {
                retry = Timer(Duration(seconds: 30 * failures), load);
              }
            },
          ));
      banner = candidate;
      await candidate.load();
    } catch (_) {
      if (mounted && request == generation) {
        banner?.dispose();
        banner = null;
        setState(() {
          loaded = false;
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    drop();
    ads.removeListener(changed);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible || !loaded || banner == null || size == null) {
      return const SizedBox.shrink();
    }
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.only(top: 9),
        decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xff29434d)))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Text('ADVERTISEMENT',
                  style: TextStyle(
                      fontSize: 7,
                      letterSpacing: 1.5,
                      color: Color(0xff819ba3)))),
          SizedBox(
              width: size!.width.toDouble(),
              height: size!.height.toDouble(),
              child: AdWidget(ad: banner!)),
        ]));
  }
}

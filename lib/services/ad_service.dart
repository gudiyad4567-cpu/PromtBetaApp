import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../config/ad_config.dart';

/// Shows a full-screen (skippable) interstitial ad, then continues with
/// whatever the user was trying to do.
///
/// IMPORTANT: ads can NEVER block the app. If the ad isn't loaded, failed,
/// is on cooldown, or AdMob isn't initialised, the action simply runs
/// immediately — the user never gets stuck.
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  InterstitialAd? _interstitial;
  bool _isLoading = false;
  bool _initialized = false;
  DateTime? _lastShownAt;

  bool get _supported => !kIsWeb && Platform.isAndroid;

  /// Call once at app start (after Firebase). Never throws.
  Future<void> init() async {
    if (!_supported) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadInterstitial();
    } catch (e) {
      debugPrint('AdMob init error: $e');
    }
  }

  void _loadInterstitial() {
    if (!_initialized || _isLoading || _interstitial != null) return;
    _isLoading = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitial = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitial = null;
          _isLoading = false;
        },
      ),
    );
  }

  bool get _cooldownPassed {
    final last = _lastShownAt;
    if (last == null) return true;
    return DateTime.now().difference(last).inSeconds >=
        AdConfig.minSecondsBetweenAds;
  }

  /// Shows an interstitial (if ready & allowed) and then runs [action].
  /// [action] is guaranteed to run exactly once.
  void showThen(BuildContext context, VoidCallback action) {
    final ad = _interstitial;

    if (!_supported || ad == null || !_cooldownPassed) {
      // No ad to show right now — just continue, and warm up the next one.
      _loadInterstitial();
      action();
      return;
    }

    bool actionRan = false;
    void runOnce() {
      if (actionRan) return;
      actionRan = true;
      if (context.mounted) action();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
        runOnce();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Interstitial failed to show: $error');
        ad.dispose();
        _interstitial = null;
        _loadInterstitial();
        runOnce();
      },
    );

    _interstitial = null;
    _lastShownAt = DateTime.now();
    ad.show();
  }
}

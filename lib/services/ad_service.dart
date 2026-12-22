import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../config/ad_config.dart';
import 'error_reporter.dart';

/// Shows a full-screen, skippable interstitial ad and then continues with
/// whatever the user was doing (e.g. opening a prompt).
///
/// Ads can NEVER block the app: if no ad is ready / it failed / cooldown is
/// running, the action simply runs immediately.
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  InterstitialAd? _interstitial;
  bool _isLoading = false;
  bool _initStarted = false;
  bool _initialized = false;
  DateTime? _lastShownAt;

  bool get _supported => !kIsWeb && Platform.isAndroid;

  /// Safe to call many times (e.g. from Home's initState). Never throws.
  Future<void> init() async {
    if (!_supported || _initStarted) return;
    _initStarted = true;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadInterstitial();
    } catch (e) {
      _initStarted = false; // allow a retry next time
      debugPrint('AdMob init error: $e');
      ErrorReporter.reportAd('AdMob init failed', e);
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
          ErrorReporter.reportAd(
            'Interstitial load failed',
            'code ${error.code} | ${error.message}\n'
            '(code 3 = No fill: ad inventory nahi mila. Nayi ad unit/unpublished app par normal hai.\n'
            ' code 1 = Invalid request: App ID / Ad Unit ID galat.\n'
            ' code 2 = Network error, code 0 = Internal error)\n'
            'AdUnit: ${AdConfig.interstitialUnitId}',
          );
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

  /// Shows an interstitial (if ready & allowed), then runs [action] exactly once.
  void showThen(BuildContext context, VoidCallback action) {
    final ad = _interstitial;

    if (!_supported || ad == null || !_cooldownPassed) {
      init(); // no-op if already started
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
        ErrorReporter.reportAd('Interstitial show failed', 'code ${error.code} | ${error.message}');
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
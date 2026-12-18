/// ADMOB CONFIG — the only Dart file you edit for ad IDs.
///
/// Real IDs are set below. While testing on YOUR OWN phone set
/// [useTestAds] = true (clicking your own live ads can get the AdMob
/// account banned). Release builds for Play Store: [useTestAds] = false.
///
/// The App ID itself lives in android/app/src/main/AndroidManifest.xml.
class AdConfig {
  AdConfig._();

  static const bool useTestAds = false;

  // Google's official test interstitial (always serves test ads).
  static const String _testInterstitialUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  // Real interstitial ad unit (prompt_copy_interstitial)
  static const String _realInterstitialUnitId =
      'ca-app-pub-8111739192333035/6302187337';

  static String get interstitialUnitId =>
      useTestAds ? _testInterstitialUnitId : _realInterstitialUnitId;

  /// Minimum gap between two interstitial ads (seconds).
  /// 0 = show on EVERY photo tap.
  static const int minSecondsBetweenAds = 60;
}

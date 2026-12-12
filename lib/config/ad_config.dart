/// ===========================================================================
///  ADMOB CONFIG  —  the ONLY place (besides AndroidManifest.xml) you edit
///  when you get your real AdMob IDs.
/// ===========================================================================
///
/// REAL IDs ARE NOW SET (useTestAds = false).
/// While you are testing on your own phone, set useTestAds = true so you never
/// click your own live ads (that can get the AdMob account banned).
/// The App ID lives in android/app/src/main/AndroidManifest.xml.
///
/// Your AdMob publisher ID is pub-8111739192333035, so your real IDs look like:
///   App ID       : ca-app-pub-8111739192333035~1234567890   (has a "~")
///   Ad unit ID   : ca-app-pub-8111739192333035/1234567890   (has a "/")
class AdConfig {
  AdConfig._();

  /// true  = Google's TEST ads (safe while developing; no revenue).
  /// false = your REAL ads (do this only for the release you publish).
  static const bool useTestAds = false;

  // Google's official test interstitial ad unit (always serves test ads).
  static const String _testInterstitialUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  // Real interstitial ad unit (prompt_copy_interstitial)
  static const String _realInterstitialUnitId =
      'ca-app-pub-8111739192333035/6302187337';

  static String get interstitialUnitId =>
      useTestAds ? _testInterstitialUnitId : _realInterstitialUnitId;

  /// Minimum gap between two interstitial ads, so users are not annoyed
  /// (and Play Store ratings don't suffer). Set to 0 to show on EVERY tap.
  static const int minSecondsBetweenAds = 60;
}

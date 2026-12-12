/// Secrets are NOT written in source code any more.
///
/// They are injected at build time from `env.json` (git-ignored):
///   flutter run                 --dart-define-from-file=env.json
///   flutter build appbundle     --release --dart-define-from-file=env.json
///   flutter build apk --release --dart-define-from-file=env.json
///
/// Copy `env.example.json` -> `env.json` and paste your NEW OneSignal REST API
/// key there. If a value is missing, the feature that needs it simply turns
/// itself off (the app never crashes).
///
/// NOTE: any value compiled into an app can in theory be extracted from the
/// APK by a determined person. This keeps keys out of your source code and
/// GitHub; for full protection, send notifications from a server instead.
class AppSecrets {
  AppSecrets._();

  static const String oneSignalRestApiKey =
      String.fromEnvironment('ONESIGNAL_REST_API_KEY');

  static bool get hasOneSignalRestApiKey => oneSignalRestApiKey.isNotEmpty;
}

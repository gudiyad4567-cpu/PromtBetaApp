/// Secrets are NOT written in source code.
/// They come from env.json (git-ignored) at build time:
///   flutter run                   --dart-define-from-file=env.json
///   flutter build appbundle       --release --dart-define-from-file=env.json
class AppSecrets {
  AppSecrets._();

  static const String oneSignalRestApiKey =
      String.fromEnvironment('ONESIGNAL_REST_API_KEY');

  static bool get hasOneSignalRestApiKey => oneSignalRestApiKey.isNotEmpty;
}

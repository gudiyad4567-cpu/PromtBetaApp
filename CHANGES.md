# PromptVerse update — what changed

## New files
- lib/config/ad_config.dart            -> AdMob IDs live here (test IDs now)
- lib/services/ad_service.dart         -> interstitial ad logic
- lib/screens/vn_templates_screen.dart -> VN templates grid (Home > "VN Templates" chip)
- lib/screens/vn_template_detail_screen.dart -> video + QR + download buttons
- lib/screens/vn_template_admin_screen.dart  -> admin: add VN template
- lib/screens/legal_screen.dart        -> Privacy Policy + Terms of Service as in-app text
- assets/splash_logo.png, assets/app_logo.png

## Updated files
- pubspec.yaml (google_mobile_ads, qr_flutter, gal, path_provider + splash config)
- android/app/src/main/AndroidManifest.xml (AdMob App ID, AD_ID, storage perm <= API 28)
- android/app/src/main/res/** (native splash: blue, padded logo, Android 12 fix)
- lib/main.dart, lib/theme/app_colors.dart (blue theme #2563EB + blue pill nav bar)
- lib/screens/splash_screen.dart, home_screen.dart, category_prompts_screen.dart,
  settings_screen.dart, about_screen.dart, admin_panel_screen.dart, welcome_screen.dart

## Go-live checklist
1. DONE: real App ID + Interstitial ID set (ad_config.dart, AndroidManifest.xml)
2. For personal testing set useTestAds = true; release with false
3. Firestore rules: allow read on `vn_templates` (signed-in), write for admin
4. flutter pub get && dart run flutter_native_splash:create (optional, regenerates native splash)
5. Play Console: Ads = Yes, Data safety (advertising ID), keep Privacy Policy URL

## Secrets (env)
- OneSignal REST API key removed from source. It now comes from `env.json`.
- Copy env.example.json -> env.json, paste the NEW key, then build with:
  flutter run --dart-define-from-file=env.json
  flutter build appbundle --release --dart-define-from-file=env.json
- env.json is git-ignored. ROTATE the old key in OneSignal (it was in the old code).

## Round 2 (screenshots wala design)
New/replaced screens: home_screen, categories_screen, category_prompts_screen, prompt_detail_screen,
video_preview_screen, about_screen, legal_screen, vn_templates_screen, vn_template_detail_screen, vn_template_admin_screen
New helpers: widgets/prompt_action_buttons.dart, utils/media_saver.dart, theme/ui_colors.dart, data/categories.dart (12 categories)
New assets: assets/logos/{gemini,chatgpt,flow}.png, assets/app_logo.png

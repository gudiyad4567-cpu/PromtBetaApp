# PromptVerse (Prompt Beta) — Flutter frontend

## Pehli baar
    flutter pub get
    flutter run --dart-define-from-file=env.json        # env.json = env.example.json ki copy (OneSignal key)
    flutter build appbundle --release --dart-define-from-file=env.json

## Is zip me kya-kya hai
- Blue theme (#2563EB) + blue pill bottom nav, naya native + Flutter splash
- Home (All ▾ dropdown, Ads, Video, VN Templates), Categories (12 categories)
- Photo par click -> AdMob interstitial (skippable) -> prompt
- Image prompt: Copy, Download, Gemini, ChatGPT  | Video prompt: Copy, Download, Gemini, Flow  (real logos: assets/logos/)
- VN Templates: video + QR, download Video / QR / dono
- About page (naya design), Privacy Policy + Terms (in-app text)
- OneSignal key env.json se (code me nahi)

## AdMob
lib/config/ad_config.dart  -> real Ad Unit ID set, useTestAds = false
android/.../AndroidManifest.xml -> real App ID set
Apne phone par test karte waqt useTestAds = true karo.

## Dhyan do
- Ye zip tumhari PURANI ZIP ke base par bana hai + sab updates. Agar tumhare paas isse naya code hai,
  to poora folder overwrite mat karo - sirf ye files copy karo (CHANGES.md me list hai).
- Flow ka logo (assets/logos/flow.png) nakal hai - asli logo milne par isi naam se replace karo.
- Firestore rules me `vn_templates` ki read permission jodo.

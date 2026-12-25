# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep Flutter plugin entrypoints used by the embedding.
-keep class io.flutter.plugins.googlemobileads.** { *; }
-keep class io.flutter.plugins.videoplayer.** { *; }

# Keep deferred-component APIs out of this app: Google's core split classes are
# optional and should not inflate the bundle.
-dontwarn com.google.android.play.core.**

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'screens/splash_screen.dart';
import 'services/theme_controller.dart';
import 'services/notification_service.dart';
import 'services/ad_service.dart';
import 'services/error_reporter.dart';
import 'theme/app_colors.dart';

void main() {
  // Har uncaught error (async bhi) ErrorReporter me jaata hai -> app me popup (Copy + Close)
  runZonedGuarded(
    () async {
      try {
        await _start();
      } catch (e, st) {
        // App start hi nahi ho paya -> full-screen error page (Copy + Close)
        ErrorReporter.showFatal(e, st, source: 'Startup crash');
      }
    },
    (error, stack) => ErrorReporter.report(error, stack, source: 'Async (zone)'),
  );
}

Future<void> _start() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Flutter + platform errors ko app ke andar dikhane ke liye
  ErrorReporter.install();

  // FIX (Problem 1 diagnosis): Flutter's default ErrorWidget in release
  // builds is a plain grey box with NO text — that's almost certainly what
  // the "grey Settings screen" screenshot is. None of the Settings-related
  // files (settings_screen.dart, theme_controller.dart, app_colors.dart,
  // profile_screen.dart, main.dart) have a build-time bug, so whatever is
  // throwing is only happening at runtime (e.g. loading the user's photo,
  // or something environment-specific) and release mode is hiding it.
  //
  // This override replaces that blank grey box with the actual error
  // message on-screen, so next time it happens you can screenshot the real
  // reason instead of just grey. Safe to ship — it only ever shows up if
  // something already crashed, so it can't make anything worse.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: Text(
        "Something went wrong:\n${details.exceptionAsString()}",
        style: const TextStyle(color: Colors.red, fontSize: 12),
        textAlign: TextAlign.center,
      ),
    );
  };

  try {
    await Firebase.initializeApp();
  } catch (e, st) {
    debugPrint("Firebase Initialization Error: $e");
    ErrorReporter.report(e, st, source: 'Startup: Firebase.initializeApp');
  }

  try {
    await ThemeController.loadTheme();
  } catch (e, st) {
    ErrorReporter.report(e, st, source: 'Startup: ThemeController');
  }

  try {
    await NotificationService.init();
  } catch (e, st) {
    ErrorReporter.report(e, st, source: 'Startup: NotificationService');
  }

  // AdMob: started in the background so it never delays app launch.
  // (AdService.init() catches its own errors — ads can never crash the app.)
  AdService.instance.init();

  // NOTE: the native splash is NOT removed here any more. SplashScreen removes
  // it right after its own first frame is painted, so the native splash and the
  // Flutter splash overlap perfectly (no white/blank flash, no logo "jump").
  runApp(const MyApp());
  ErrorReporter.markStarted(); // start se pehle ke errors ab popup me dikhenge
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,
      builder: (context, currentMode, _) {
        return MaterialApp(
          navigatorKey: ErrorReporter.navigatorKey, // error popup ke liye
          title: 'Prompt Beta',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            brightness: Brightness.light,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primaryDark,
              brightness: Brightness.light,
              primary: AppColors.primaryDark,
              secondary: AppColors.primary,
            ),
            scaffoldBackgroundColor: AppColors.lightBackground,
            cardColor: AppColors.lightSurface,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: AppColors.primaryDark,
            ),
            // Blue pill bottom navigation (Home / Prompts / Help / Profile)
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: AppColors.lightSurface,
              surfaceTintColor: Colors.transparent,
              indicatorColor: AppColors.primaryDark,
              indicatorShape: const StadiumBorder(),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return IconThemeData(
                  color: selected ? Colors.white : AppColors.slateMuted,
                );
              }),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primaryDark : AppColors.slateMuted,
                );
              }),
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primaryDark,
              brightness: Brightness.dark,
              primary: AppColors.primary,
              secondary: AppColors.primaryDark,
            ),
            scaffoldBackgroundColor: AppColors.darkBackground,
            cardColor: AppColors.darkSurface,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: Colors.white,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: AppColors.darkSurface,
              surfaceTintColor: Colors.transparent,
              indicatorColor: AppColors.primaryDark,
              indicatorShape: const StadiumBorder(),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return IconThemeData(
                  color: selected ? Colors.white : const Color(0xFF94A3B8),
                );
              }),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? Colors.white : const Color(0xFF94A3B8),
                );
              }),
            ),
          ),
          // No login/signup gate for normal users — splash decides where to go.
          home: const SplashScreen(),
        );
      },
    );
  }
}
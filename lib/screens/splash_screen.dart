import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import 'main_navigation.dart';
import 'welcome_screen.dart';

const String kSeenWelcomePrefKey = "seen_welcome_v1";

/// Flutter-side splash. It is built to be a perfect continuation of the NATIVE
/// splash:
///   * same brand blue (#2563EB) at the top of the gradient,
///   * same padded logo image (assets/splash_logo.png), same size (288 dp),
///     same exact screen center,
/// so when the native splash is removed there is no flash and no logo jump.
/// Only the tagline "Discover • Create • Inspire" and the progress bar fade in.
///
/// While it's up, it silently ensures a Firebase session exists (anonymous
/// if needed, so Firestore-backed features like Gift Code / Likes still
/// work) — normal users never see a login screen. Then it routes to the
/// Welcome/onboarding screen on first-ever launch only, or straight to Home
/// on every later launch.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // The native splash can only be removed once per app launch (e.g. after
  // Log Out this screen is shown again, and must not call remove() twice).
  static bool _nativeSplashRemoved = false;

  final AuthService _authService = AuthService();
  bool _showRetry = false;
  bool _showExtras = false; // tagline + progress fade-in

  @override
  void initState() {
    super.initState();

    // Remove the native splash only AFTER this screen's first frame is on
    // screen -> seamless native -> Flutter hand-off.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_nativeSplashRemoved) {
        _nativeSplashRemoved = true;
        FlutterNativeSplash.remove();
      }
      if (mounted) setState(() => _showExtras = true);
    });

    _prepare();
  }

  Future<void> _prepare() async {
    await Future.delayed(const Duration(milliseconds: 1400));
    await _ensureSessionAndGo();
  }

  Future<void> _ensureSessionAndGo() async {
    if (mounted) setState(() => _showRetry = false);

    User? user = FirebaseAuth.instance.currentUser;
    user ??= await _authService.signInAsGuest();

    if (!mounted) return;

    if (user == null) {
      // Rare (e.g. no internet on first ever launch). Don't trap the user
      // behind a login screen — just offer a quiet retry.
      setState(() => _showRetry = true);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final bool seenWelcome = prefs.getBool(kSeenWelcomePrefKey) ?? false;

    if (!mounted) return;

    if (seenWelcome) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainNavigationScreen(user: user!)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => WelcomeScreen(user: user!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenH = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            // Top color == native splash color, so the hand-off is invisible.
            colors: [AppColors.primaryDark, AppColors.primaryDeep],
          ),
        ),
        // No SafeArea on purpose: the logo must sit at the exact screen
        // center, like the native splash does.
        child: Stack(
          children: [
            // Logo — exact center, same 288 dp box as the native splash image.
            Center(
              child: Image.asset(
                'assets/splash_logo.png',
                width: 288,
                height: 288,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),

            // Tagline, just under the logo
            Positioned(
              left: 0,
              right: 0,
              top: screenH / 2 + 112,
              child: AnimatedOpacity(
                opacity: _showExtras ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                child: Text(
                  "Discover • Create • Inspire",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.72),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),

            // Progress bar (or retry) near the bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 64,
              child: AnimatedOpacity(
                opacity: _showExtras ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                child: Center(
                  child: _showRetry
                      ? TextButton(
                          onPressed: _ensureSessionAndGo,
                          child: const Text(
                            "Tap to continue",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : SizedBox(
                          width: 150,
                          height: 5,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              backgroundColor: Colors.white.withOpacity(0.22),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

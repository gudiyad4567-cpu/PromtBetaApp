import 'dart:async';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

/// ===========================================================================
///  IN-APP ERROR SYSTEM
///  Koi bhi error aaye to app ke upar popup me dikhta hai:
///    * poora error + stack trace
///    * [Copy] button -> poora error clipboard me
///    * [Close] button -> popup band
///  Codespaces/APK testing me logcat nahi hota, isliye ye zaroori hai.
///
///  PLAY STORE release se pehle dono ko false kar do:
/// ===========================================================================
const bool kShowErrorsInApp = true;     // sab errors popup me
const bool kShowAdErrorsInApp = true;   // ad load/show errors popup me (AdMob testing)

class ErrorReporter {
  ErrorReporter._();

  /// MaterialApp(navigatorKey: ErrorReporter.navigatorKey) me lagana hai.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final ValueNotifier<List<String>> _errors = ValueNotifier<List<String>>([]);
  static final Map<String, DateTime> _recent = {};
  static bool _dialogOpen = false;
  static bool _installed = false;
  static int _counter = 0;

  /// main() me runApp ke baad true hota hai (markStarted).
  static bool appStarted = false;

  /// runApp ke baad call karo: start se pehle jo errors aaye the wo ab popup me dikhte hain.
  static void markStarted() {
    appStarted = true;
    _showSoon();
  }

  /// FlutterError + PlatformDispatcher errors pakadta hai.
  static void install() {
    if (_installed) return;
    _installed = true;

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details); // console log pehle jaisa
      report(
        details.exception,
        details.stack,
        source: 'Flutter${details.library != null ? ' (${details.library})' : ''}',
        context: details.context?.toDescription(),
      );
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      report(error, stack, source: 'Platform');
      return true;
    };
  }

  // ------------------------------------------------------------ public API

  /// Koi bhi error yahan bhejo.
  static void report(
    Object error,
    StackTrace? stack, {
    String source = 'App',
    String? context,
  }) {
    if (!kShowErrorsInApp) return;
    try {
      final text = _format(error, stack, source, context);

      // Same error baar-baar aaye to spam na ho (10 sec)
      final key = '$source|${error.toString().split('\n').first}';
      final now = DateTime.now();
      final last = _recent[key];
      if (last != null && now.difference(last).inSeconds < 10) return;
      _recent[key] = now;

      final list = [text, ..._errors.value];
      if (list.length > 15) list.removeRange(15, list.length);

      // Microtask: build ke beech me notifier update nahi karte (setState-during-build se bachne ke liye)
      scheduleMicrotask(() {
        _errors.value = list;
        if (appStarted) _showSoon(); // app start hone se pehle wale errors start ke baad dikhenge
      });
    } catch (_) {
      // error reporter khud kabhi crash nahi karna chahiye
    }
  }

  /// Ads ki errors (load fail / show fail). kShowAdErrorsInApp se on/off.
  static final Set<String> _adShown = {};
  static void reportAd(String title, Object error) {
    if (!kShowAdErrorsInApp) return;
    // Ek hi ad-error session me baar-baar popup na ho
    if (!_adShown.add('$title|${error.toString().split('\n').first}')) return;
    report(error, null, source: 'AdMob: $title');
  }

  /// App start hone se pehle crash: poora screen error page (copy + close).
  static void showFatal(Object error, StackTrace? stack, {String source = 'Startup'}) {
    try {
      FlutterNativeSplash.remove();
    } catch (_) {}
    runApp(_FatalErrorApp(text: _format(error, stack, source, null)));
  }

  // --------------------------------------------------------------- internals

  static String _format(Object error, StackTrace? stack, String source, String? context) {
    _counter++;
    final buf = StringBuffer()
      ..writeln('===== ERROR #$_counter =====')
      ..writeln('Time   : ${DateTime.now().toIso8601String()}')
      ..writeln('Source : $source');
    if (context != null && context.isNotEmpty) buf.writeln('Where  : $context');
    buf
      ..writeln('Error  : $error')
      ..writeln('Type   : ${error.runtimeType}');
    if (stack != null) {
      final lines = stack.toString().split('\n').where((l) => l.trim().isNotEmpty).take(30);
      buf
        ..writeln('Stack  :')
        ..writeln(lines.join('\n'));
    }
    return buf.toString();
  }

  static void _showSoon([int attempt = 0]) {
    if (_dialogOpen || _errors.value.isEmpty) return;
    Future.delayed(Duration(milliseconds: attempt == 0 ? 250 : 500), () {
      if (_dialogOpen || _errors.value.isEmpty) return;
      final ctx = navigatorKey.currentState?.overlay?.context ?? navigatorKey.currentContext;
      if (ctx == null) {
        if (attempt < 30) _showSoon(attempt + 1); // navigator abhi ready nahi
        return;
      }
      _dialogOpen = true;
      showDialog<void>(
        context: ctx,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (_) => const _ErrorDialog(),
      ).whenComplete(() => _dialogOpen = false);
    });
  }

  static void _clear() => _errors.value = [];
}

// =============================================================================
//  Popup (app chal raha ho tab)
// =============================================================================
class _ErrorDialog extends StatefulWidget {
  const _ErrorDialog();

  @override
  State<_ErrorDialog> createState() => _ErrorDialogState();
}

class _ErrorDialogState extends State<_ErrorDialog> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.55;

    return ValueListenableBuilder<List<String>>(
      valueListenable: ErrorReporter._errors,
      builder: (context, list, _) {
        final all = list.join('\n');
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          title: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  list.length > 1 ? 'Error aaya (${list.length})' : 'Error aaya',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH),
              child: Scrollbar(
                child: SingleChildScrollView(
                  child: SelectableText(
                    all.isEmpty ? '(no error)' : all,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, height: 1.35),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton.icon(
              icon: Icon(_copied ? Icons.check : Icons.copy_rounded, size: 18),
              label: Text(_copied ? 'Copied ✓' : 'Copy'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: all));
                if (mounted) setState(() => _copied = true);
                await Future.delayed(const Duration(seconds: 2));
                if (mounted) setState(() => _copied = false);
              },
            ),
            FilledButton(
              onPressed: () {
                ErrorReporter._clear();
                Navigator.of(context, rootNavigator: true).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

// =============================================================================
//  Full-screen error page (app start hone se pehle crash)
// =============================================================================
class _FatalErrorApp extends StatefulWidget {
  final String text;
  const _FatalErrorApp({required this.text});

  @override
  State<_FatalErrorApp> createState() => _FatalErrorAppState();
}

class _FatalErrorAppState extends State<_FatalErrorApp> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red, size: 28),
                    SizedBox(width: 8),
                    Text('App start nahi ho paya',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        widget.text,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, height: 1.35),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(_copied ? Icons.check : Icons.copy_rounded),
                        label: Text(_copied ? 'Copied ✓' : 'Copy'),
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: widget.text));
                          if (mounted) setState(() => _copied = true);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => SystemNavigator.pop(),
                        child: const Text('Close'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
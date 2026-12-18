import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/ui_colors.dart';

/// Official app links used by the Gemini / ChatGPT / Flow buttons.
class AiLinks {
  AiLinks._();
  static const String gemini = 'https://gemini.google.com/app';
  static const String chatgpt = 'https://chatgpt.com/';
  static const String flow = 'https://labs.google/fx/tools/flow';
}

/// Opens [url] in the installed app if there is one (Android app links),
/// otherwise in the browser.
Future<bool> openExternal(String url) async {
  try {
    return await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Filled pill button (Copy / Download).
class PillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;
  final bool loading;

  const PillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color.withOpacity(0.6),
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.25),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        onPressed: loading ? null : onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            else
              Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined pill with the app's REAL logo (Gemini / ChatGPT / Flow).
class AiAppButton extends StatelessWidget {
  final String label;
  final String logoAsset; // assets/logos/xxx.png
  final bool tintWhiteInDark; // ChatGPT logo is black -> white in dark mode
  final VoidCallback onPressed;

  const AiAppButton({
    super.key,
    required this.label,
    required this.logoAsset,
    required this.onPressed,
    this.tintWhiteInDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: isDark ? UiColors.darkSurface : Colors.white,
          side: BorderSide(
            color: isDark ? Colors.white24 : UiColors.border,
            width: 1.5,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              logoAsset,
              width: 26,
              height: 26,
              filterQuality: FilterQuality.high,
              color: (tintWhiteInDark && isDark) ? Colors.white : null,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? Colors.white : UiColors.slateText,
                  fontWeight: FontWeight.w800,
                  fontSize: 16.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

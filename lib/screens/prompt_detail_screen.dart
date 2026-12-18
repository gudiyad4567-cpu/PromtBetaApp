import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/ui_colors.dart';
import '../services/rating_service.dart';
import '../widgets/rating_dialog.dart';
import '../widgets/prompt_action_buttons.dart';
import '../utils/media_saver.dart';

/// Image prompt detail: image, prompt text, Copy + Download, and direct
/// "open in Gemini / ChatGPT" buttons (prompt is copied automatically).
class PromptDetailScreen extends StatefulWidget {
  final String docId;
  final String imageUrl;
  final String promptText;
  final String category;
  final int initialLikes;

  const PromptDetailScreen({
    super.key,
    required this.docId,
    required this.imageUrl,
    required this.promptText,
    required this.category,
    this.initialLikes = 0,
  });

  @override
  State<PromptDetailScreen> createState() => _PromptDetailScreenState();
}

class _PromptDetailScreenState extends State<PromptDetailScreen> {
  bool _downloading = false;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _afterCopy() async {
    final shouldPrompt = await RatingService.registerCopyAndCheckShouldPrompt();
    if (shouldPrompt && mounted) {
      showDialog(context: context, builder: (_) => const RatingDialog());
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.promptText));
    _snack("Prompt copied!");
    await _afterCopy();
  }

  Future<void> _copyAndOpen(String url, String appName) async {
    await Clipboard.setData(ClipboardData(text: widget.promptText));
    _snack("Prompt copied! Opening $appName...");
    final ok = await openExternal(url);
    if (!ok) _snack("Could not open $appName");
    await _afterCopy();
  }

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    try {
      await MediaSaver.saveImage(widget.imageUrl);
      _snack("✅ Image saved to your gallery");
    } catch (e) {
      _snack("Download failed: ${MediaSaver.friendlyError(e)}");
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category,
          style: const TextStyle(
            color: UiColors.primaryDark,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Image ----
            ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: CachedNetworkImage(
                  imageUrl: widget.imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Container(color: Colors.grey.withOpacity(0.2)),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey.withOpacity(0.2),
                    child: const Center(
                      child: Icon(Icons.broken_image, size: 50),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // ---- "Prompt" heading ----
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: UiColors.primaryDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_awesome,
                      size: 20, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Text(
                  "Prompt",
                  style: TextStyle(
                    color: UiColors.primaryDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ---- Prompt text card ----
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? UiColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isDark ? Colors.white12 : UiColors.border,
                  width: 1.5,
                ),
              ),
              child: SelectableText(
                widget.promptText,
                style: TextStyle(
                  fontSize: 16.5,
                  height: 1.6,
                  color: isDark ? Colors.white : UiColors.slateText,
                ),
              ),
            ),

            const SizedBox(height: 22),

            // ---- Copy + Download ----
            Row(
              children: [
                Expanded(
                  child: PillButton(
                    label: "Copy",
                    icon: Icons.copy_rounded,
                    color: isDark ? UiColors.primaryDark : Colors.black,
                    onPressed: _copy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PillButton(
                    label: "Download",
                    icon: Icons.download_rounded,
                    color: UiColors.primaryDeep,
                    loading: _downloading,
                    onPressed: _download,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ---- Gemini + ChatGPT (real logos) ----
            Row(
              children: [
                Expanded(
                  child: AiAppButton(
                    label: "Gemini",
                    logoAsset: 'assets/logos/gemini.png',
                    onPressed: () => _copyAndOpen(AiLinks.gemini, "Gemini"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AiAppButton(
                    label: "ChatGPT",
                    logoAsset: 'assets/logos/chatgpt.png',
                    tintWhiteInDark: true,
                    onPressed: () => _copyAndOpen(AiLinks.chatgpt, "ChatGPT"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

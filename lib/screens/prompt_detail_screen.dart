import '../theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/rating_service.dart';
import '../services/like_service.dart';
import '../widgets/rating_dialog.dart';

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
  late bool _liked;
  late int _likeCount;

  @override
  void initState() {
    super.initState();
    _liked = LikeService.isLiked(widget.docId);
    _likeCount = widget.initialLikes;
  }

  Future<void> _toggleLike() async {
    setState(() {
      _liked = !_liked;
      _likeCount = (_likeCount + (_liked ? 1 : -1)).clamp(0, 1 << 30);
    });
    await LikeService.toggleLike(widget.docId);
  }

  Future<void> _afterCopy(BuildContext context) async {
    final shouldPrompt = await RatingService.registerCopyAndCheckShouldPrompt();
    if (shouldPrompt && context.mounted) {
      showDialog(context: context, builder: (_) => const RatingDialog());
    }
  }

  Future<void> _copyAndOpen(BuildContext context, String url, String appName) async {
    await Clipboard.setData(ClipboardData(text: widget.promptText));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Prompt copied! Opening $appName...")),
      );
    }
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    await _afterCopy(context);
  }

  @override
  Widget build(BuildContext context) {
    // Real device safe-area bottom inset (gesture bar / 3-button nav bar height).
    final double bottomSafeInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Full-bleed hero image with gradient + category chip + like button
            Stack(
              children: [
                Hero(
                  tag: widget.imageUrl,
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: CachedNetworkImage(
                      imageUrl: widget.imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: Colors.grey[300]),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[300],
                        child: const Center(child: Icon(Icons.broken_image, size: 50)),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 90,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.55)],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  bottom: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, size: 13, color: Colors.white),
                        const SizedBox(width: 5),
                        Text(
                          widget.category,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                // Like button (top-right of hero image)
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: GestureDetector(
                    onTap: _toggleLike,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.45),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _liked ? Icons.favorite : Icons.favorite_border,
                            size: 17,
                            color: _liked ? AppColors.accent : Colors.white,
                          ),
                          if (_likeCount > 0) ...[
                            const SizedBox(width: 5),
                            Text(
                              "$_likeCount",
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: EdgeInsets.fromLTRB(18, 20, 18, 24 + bottomSafeInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.auto_awesome_outlined, size: 18, color: AppColors.primaryDark),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Prompt",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Prompt text in a soft card for readability + visual separation
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: SelectableText(
                      widget.promptText,
                      style: const TextStyle(fontSize: 14.5, height: 1.5),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Copy button — full width, primary action
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryDark,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.copy_rounded, color: Colors.white, size: 20),
                      label: const Text(
                        "Copy Prompt",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                      onPressed: () async {
                        Clipboard.setData(ClipboardData(text: widget.promptText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Prompt Copied!")),
                        );
                        await _afterCopy(context);
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryDark,
                            side: BorderSide(color: AppColors.primaryDark.withOpacity(0.4)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: const Text("Gemini", style: TextStyle(fontWeight: FontWeight.w600)),
                          onPressed: () => _copyAndOpen(context, "https://gemini.google.com/app", "Gemini"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accent,
                            side: BorderSide(color: AppColors.accent.withOpacity(0.4)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: const Text("ChatGPT", style: TextStyle(fontWeight: FontWeight.w600)),
                          onPressed: () => _copyAndOpen(context, "https://chat.openai.com", "ChatGPT"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

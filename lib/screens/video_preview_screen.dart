import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../theme/ui_colors.dart';
import '../services/rating_service.dart';
import '../widgets/rating_dialog.dart';
import '../widgets/prompt_action_buttons.dart';
import '../utils/media_saver.dart';

/// Video prompt detail: video, prompt text, Copy + Download (video),
/// and direct "open in Gemini / Flow" buttons (prompt is copied automatically).
class VideoPreviewScreen extends StatefulWidget {
  final String videoUrl;
  final String caption;
  final String category;

  const VideoPreviewScreen({
    super.key,
    required this.videoUrl,
    required this.caption,
    this.category = "Video",
  });

  @override
  State<VideoPreviewScreen> createState() => _VideoPreviewScreenState();
}

class _VideoPreviewScreenState extends State<VideoPreviewScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller!.initialize();
      _controller!.setLooping(true);
      _controller!.play();
      if (mounted) setState(() => _isInitialized = true);
    } catch (e) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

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
    await Clipboard.setData(ClipboardData(text: widget.caption));
    _snack("Prompt copied!");
    await _afterCopy();
  }

  Future<void> _copyAndOpen(String url, String appName) async {
    await Clipboard.setData(ClipboardData(text: widget.caption));
    _snack("Prompt copied! Opening $appName...");
    final ok = await openExternal(url);
    if (!ok) _snack("Could not open $appName");
    await _afterCopy();
  }

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    try {
      await MediaSaver.saveVideo(widget.videoUrl);
      _snack("✅ Video saved to your gallery");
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
    final bool hasCaption = widget.caption.trim().isNotEmpty;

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
            // ---- Video ----
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: AspectRatio(
                    aspectRatio:
                        _isInitialized ? _controller!.value.aspectRatio : 16 / 9,
                    child: _hasError
                        ? Container(
                            color: Colors.grey.withOpacity(0.25),
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 50),
                            ),
                          )
                        : _isInitialized
                            ? GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _controller!.value.isPlaying
                                        ? _controller!.pause()
                                        : _controller!.play();
                                  });
                                },
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    VideoPlayer(_controller!),
                                    if (!_controller!.value.isPlaying)
                                      const Icon(Icons.play_circle_fill,
                                          color: Colors.white70, size: 56),
                                  ],
                                ),
                              )
                            : Container(
                                color: Colors.black12,
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: UiColors.primaryDark,
                                  ),
                                ),
                              ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            if (hasCaption) ...[
              const Text(
                "Prompt",
                style: TextStyle(
                  color: UiColors.primaryDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 14),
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
                  widget.caption,
                  style: TextStyle(
                    fontSize: 16.5,
                    height: 1.6,
                    color: isDark ? Colors.white : UiColors.slateText,
                  ),
                ),
              ),
              const SizedBox(height: 22),
            ],

            // ---- Copy + Download ----
            Row(
              children: [
                if (hasCaption) ...[
                  Expanded(
                    child: PillButton(
                      label: "Copy",
                      icon: Icons.copy_rounded,
                      color: UiColors.primaryDark,
                      onPressed: _copy,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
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

            // ---- Gemini + Flow (real logos) ----
            if (hasCaption) ...[
              const SizedBox(height: 12),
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
                      label: "Flow",
                      logoAsset: 'assets/logos/flow.png',
                      onPressed: () => _copyAndOpen(AiLinks.flow, "Flow"),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

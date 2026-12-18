import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../theme/ui_colors.dart';
import '../utils/media_saver.dart';

/// VN template detail: the template VIDEO on top, its QR code below, and
/// buttons to download the video, the QR, or both to the phone gallery.
///
/// QR source (either works):
///   * `qrImageUrl` — a ready-made QR image (uploaded by admin), or
///   * `qrLink`     — a VN template link; the QR is generated in the app.
class VnTemplateDetailScreen extends StatefulWidget {
  final String title;
  final String videoUrl;
  final String qrImageUrl;
  final String qrLink;

  const VnTemplateDetailScreen({
    super.key,
    required this.title,
    required this.videoUrl,
    this.qrImageUrl = "",
    this.qrLink = "",
  });

  @override
  State<VnTemplateDetailScreen> createState() => _VnTemplateDetailScreenState();
}

class _VnTemplateDetailScreenState extends State<VnTemplateDetailScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  bool _downloadingVideo = false;
  bool _downloadingQr = false;

  bool get _hasQrImage => widget.qrImageUrl.trim().isNotEmpty;
  bool get _hasQrLink => widget.qrLink.trim().isNotEmpty;
  bool get _hasQr => _hasQrImage || _hasQrLink;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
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

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // -------------------------------------------------------------- downloads

  Future<bool> _saveVideo({bool silent = false}) async {
    if (_downloadingVideo) return false;
    setState(() => _downloadingVideo = true);
    try {
      await MediaSaver.saveVideo(widget.videoUrl);
      if (!silent) _msg("✅ Video saved to your gallery");
      return true;
    } catch (e) {
      _msg("Video download failed: ${MediaSaver.friendlyError(e)}");
      return false;
    } finally {
      if (mounted) setState(() => _downloadingVideo = false);
    }
  }

  Future<bool> _saveQr({bool silent = false}) async {
    if (!_hasQr || _downloadingQr) return false;
    setState(() => _downloadingQr = true);
    try {
      if (_hasQrImage) {
        await MediaSaver.saveImage(widget.qrImageUrl);
      } else {
        await MediaSaver.saveQrFromText(widget.qrLink.trim());
      }
      if (!silent) _msg("✅ QR saved to your gallery");
      return true;
    } catch (e) {
      _msg("QR download failed: ${MediaSaver.friendlyError(e)}");
      return false;
    } finally {
      if (mounted) setState(() => _downloadingQr = false);
    }
  }

  Future<void> _saveBoth() async {
    final okVideo = await _saveVideo(silent: true);
    final okQr = _hasQr ? await _saveQr(silent: true) : true;
    if (okVideo && okQr) {
      _msg(_hasQr
          ? "✅ Video and QR saved to your gallery"
          : "✅ Video saved to your gallery");
    }
  }

  // ------------------------------------------------------------------- UI

  Widget _qrCard(bool isDark) {
    final Widget qr;
    if (_hasQrImage) {
      qr = CachedNetworkImage(
        imageUrl: widget.qrImageUrl,
        width: 200,
        height: 200,
        fit: BoxFit.contain,
        placeholder: (context, url) => const SizedBox(
          width: 200,
          height: 200,
          child: Center(
            child: CircularProgressIndicator(color: UiColors.primaryDark),
          ),
        ),
        errorWidget: (context, url, error) => const SizedBox(
          width: 200,
          height: 200,
          child: Center(child: Icon(Icons.broken_image, size: 48)),
        ),
      );
    } else {
      qr = QrImageView(
        data: widget.qrLink.trim(),
        version: QrVersions.auto,
        size: 200,
        backgroundColor: Colors.white,
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white12 : UiColors.primaryLight,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.qr_code_2_rounded,
                  color: UiColors.primaryDark, size: 20),
              SizedBox(width: 6),
              Text(
                "Scan QR to open in VN",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.withOpacity(0.25)),
            ),
            child: qr,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool busy = _downloadingVideo || _downloadingQr;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- VIDEO ----
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.55,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio:
                          _isInitialized ? _controller!.value.aspectRatio : 9 / 16,
                      child: _hasError
                          ? Container(
                              color: Colors.grey[300],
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

              const SizedBox(height: 18),

              // ---- QR (below the video) ----
              if (_hasQr) _qrCard(isDark),
              if (!_hasQr)
                Text(
                  "QR code is not available for this template yet.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),

              const SizedBox(height: 20),

              // ---- DOWNLOAD BUTTONS ----
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: UiColors.primaryDark,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.download_rounded, color: Colors.white),
                label: Text(
                  busy ? "Downloading..." : "Download Video + QR",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                onPressed: busy ? null : _saveBoth,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: UiColors.primaryDark,
                        side: BorderSide(
                          color: UiColors.primaryDark.withOpacity(0.4),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.videocam_outlined, size: 20),
                      label: const Text(
                        "Video",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onPressed: busy ? null : () => _saveVideo(),
                    ),
                  ),
                  if (_hasQr) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: UiColors.primaryDark,
                          side: BorderSide(
                            color: UiColors.primaryDark.withOpacity(0.4),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                        label: const Text(
                          "QR",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        onPressed: busy ? null : () => _saveQr(),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(
                "Files are saved in your gallery (album: PromptVerse).",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

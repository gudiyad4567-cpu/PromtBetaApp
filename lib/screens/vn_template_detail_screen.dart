import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:gal/gal.dart';
import '../theme/app_colors.dart';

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

  // ---------------------------------------------------------------- helpers

  Future<void> _ensureGalleryAccess() async {
    final has = await Gal.hasAccess(toAlbum: true);
    if (!has) {
      final granted = await Gal.requestAccess(toAlbum: true);
      if (!granted) {
        throw Exception("Gallery permission denied");
      }
    }
  }

  /// Streams a remote file to a temp file (safe for large videos).
  Future<String> _downloadToTemp(String url, String ext) async {
    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/vn_${DateTime.now().millisecondsSinceEpoch}.$ext');

    final client = http.Client();
    try {
      final response = await client
          .send(http.Request('GET', Uri.parse(url)))
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) {
        throw Exception("Download failed (${response.statusCode})");
      }
      final sink = file.openWrite();
      await response.stream.pipe(sink);
    } finally {
      client.close();
    }
    return file.path;
  }

  /// Renders the QR (from [qrLink]) to a PNG file with a white quiet-zone
  /// border, so it scans reliably.
  Future<String> _renderQrToTemp(String data) async {
    final painter = QrPainter(
      data: data,
      version: QrVersions.auto,
      gapless: true,
    );

    const double total = 1200;
    const double pad = 100;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, total, total),
      Paint()..color = Colors.white,
    );
    canvas.translate(pad, pad);
    painter.paint(canvas, const Size(total - 2 * pad, total - 2 * pad));

    final image =
        await recorder.endRecording().toImage(total.toInt(), total.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw Exception("Could not create QR image");

    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/vn_qr_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    return file.path;
  }

  String _extOf(String url, String fallback) {
    final clean = url.split('?').first;
    final dot = clean.lastIndexOf('.');
    if (dot == -1 || clean.length - dot > 6) return fallback;
    return clean.substring(dot + 1).toLowerCase();
  }

  // -------------------------------------------------------------- downloads

  Future<bool> _saveVideo({bool silent = false}) async {
    if (_downloadingVideo) return false;
    setState(() => _downloadingVideo = true);
    try {
      await _ensureGalleryAccess();
      final path =
          await _downloadToTemp(widget.videoUrl, _extOf(widget.videoUrl, 'mp4'));
      await Gal.putVideo(path, album: 'PromptVerse');
      if (!silent) _msg("✅ Video saved to your gallery");
      return true;
    } catch (e) {
      _msg("Video download failed: ${_friendly(e)}");
      return false;
    } finally {
      if (mounted) setState(() => _downloadingVideo = false);
    }
  }

  Future<bool> _saveQr({bool silent = false}) async {
    if (!_hasQr || _downloadingQr) return false;
    setState(() => _downloadingQr = true);
    try {
      await _ensureGalleryAccess();
      final String path = _hasQrImage
          ? await _downloadToTemp(
              widget.qrImageUrl, _extOf(widget.qrImageUrl, 'png'))
          : await _renderQrToTemp(widget.qrLink.trim());
      await Gal.putImage(path, album: 'PromptVerse');
      if (!silent) _msg("✅ QR saved to your gallery");
      return true;
    } catch (e) {
      _msg("QR download failed: ${_friendly(e)}");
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

  String _friendly(Object e) {
    final s = e.toString().replaceFirst('Exception: ', '');
    return s.length > 90 ? '${s.substring(0, 90)}…' : s;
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
            child: CircularProgressIndicator(color: AppColors.primaryDark),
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
          color: isDark ? Colors.white12 : AppColors.primaryLight,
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
                  color: AppColors.primaryDark, size: 20),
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
                                      color: AppColors.primaryDark,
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
                  backgroundColor: AppColors.primaryDark,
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
                        foregroundColor: AppColors.primaryDark,
                        side: BorderSide(
                          color: AppColors.primaryDark.withOpacity(0.4),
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
                          foregroundColor: AppColors.primaryDark,
                          side: BorderSide(
                            color: AppColors.primaryDark.withOpacity(0.4),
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

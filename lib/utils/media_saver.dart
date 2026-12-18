import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Saves images / videos / QR codes to the phone gallery (album "PromptVerse").
class MediaSaver {
  MediaSaver._();

  static const String album = 'PromptVerse';

  static Future<void> _ensureAccess() async {
    final has = await Gal.hasAccess(toAlbum: true);
    if (!has) {
      final granted = await Gal.requestAccess(toAlbum: true);
      if (!granted) throw Exception('Gallery permission denied');
    }
  }

  static String _extOf(String url, String fallback, List<String> allowed) {
    final clean = url.split('?').first;
    final dot = clean.lastIndexOf('.');
    if (dot == -1) return fallback;
    final ext = clean.substring(dot + 1).toLowerCase();
    return allowed.contains(ext) ? ext : fallback;
  }

  /// Streams a remote file into a temp file (safe for big videos).
  static Future<String> _downloadToTemp(String url, String ext) async {
    final dir = await getTemporaryDirectory();
    final file =
        File('${dir.path}/pv_${DateTime.now().millisecondsSinceEpoch}.$ext');

    final client = http.Client();
    try {
      final response = await client
          .send(http.Request('GET', Uri.parse(url)))
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) {
        throw Exception('Download failed (${response.statusCode})');
      }
      final sink = file.openWrite();
      await response.stream.pipe(sink);
    } finally {
      client.close();
    }
    return file.path;
  }

  static Future<void> saveImage(String url) async {
    if (url.trim().isEmpty) throw Exception('No image to download');
    await _ensureAccess();
    final path = await _downloadToTemp(
      url,
      _extOf(url, 'jpg', ['jpg', 'jpeg', 'png', 'webp', 'gif']),
    );
    await Gal.putImage(path, album: album);
  }

  static Future<void> saveVideo(String url) async {
    if (url.trim().isEmpty) throw Exception('No video to download');
    await _ensureAccess();
    final path = await _downloadToTemp(
      url,
      _extOf(url, 'mp4', ['mp4', 'mov', 'webm', 'mkv', '3gp']),
    );
    await Gal.putVideo(path, album: album);
  }

  /// Generates a QR PNG (with white border so it scans well) from [data]
  /// and saves it to the gallery.
  static Future<void> saveQrFromText(String data) async {
    await _ensureAccess();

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
    if (bytes == null) throw Exception('Could not create QR image');

    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/pv_qr_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    await Gal.putImage(file.path, album: album);
  }

  static String friendlyError(Object e) {
    final s = e.toString().replaceFirst('Exception: ', '');
    return s.length > 90 ? '${s.substring(0, 90)}…' : s;
  }
}

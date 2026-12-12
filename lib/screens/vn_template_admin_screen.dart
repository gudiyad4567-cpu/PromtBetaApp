import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';

/// Admin-only screen: add a VN template (video + QR) to Firestore
/// collection `vn_templates`.
///
/// QR: pick a ready QR image OR paste the VN template link (the app will
/// generate the QR itself). If both are given, the QR image is used.
class VnTemplateAdminScreen extends StatefulWidget {
  const VnTemplateAdminScreen({super.key});

  @override
  State<VnTemplateAdminScreen> createState() => _VnTemplateAdminScreenState();
}

class _VnTemplateAdminScreenState extends State<VnTemplateAdminScreen> {
  // Same Cloudinary account/preset the admin panel already uses.
  static const String _cloudName = "promtverse";
  static const String _uploadPreset = "my_upload_preset";

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _videoFile;
  File? _qrFile;
  bool _isUploading = false;
  String _status = "";

  @override
  void dispose() {
    _titleController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final XFile? picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked != null) setState(() => _videoFile = File(picked.path));
  }

  Future<void> _pickQr() async {
    final XFile? picked =
        await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (picked != null) setState(() => _qrFile = File(picked.path));
  }

  Future<String> _upload(File file, {required bool isVideo}) async {
    final kind = isVideo ? 'video' : 'image';
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/$kind/upload'),
    );
    request.fields['upload_preset'] = _uploadPreset;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final response = await request.send().timeout(
          Duration(seconds: isVideo ? 120 : 40),
          onTimeout: () => throw TimeoutException("Upload timeout"),
        );
    final body = await response.stream.bytesToString();
    final json = jsonDecode(body);
    if (response.statusCode == 200) {
      return json['secure_url'] as String;
    }
    throw Exception(json['error']?['message'] ?? 'Upload failed');
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final link = _linkController.text.trim();

    if (title.isEmpty) {
      _toast("Please enter a title");
      return;
    }
    if (_videoFile == null) {
      _toast("Please pick the template video");
      return;
    }
    if (_qrFile == null && link.isEmpty) {
      _toast("Pick a QR image or paste the VN template link");
      return;
    }

    setState(() {
      _isUploading = true;
      _status = "Uploading video...";
    });

    try {
      final videoUrl = await _upload(_videoFile!, isVideo: true);

      String qrImageUrl = "";
      if (_qrFile != null) {
        if (mounted) setState(() => _status = "Uploading QR image...");
        qrImageUrl = await _upload(_qrFile!, isVideo: false);
      }

      if (mounted) setState(() => _status = "Saving...");
      await FirebaseFirestore.instance.collection('vn_templates').add({
        'title': title,
        'videoUrl': videoUrl,
        'qrImageUrl': qrImageUrl,
        'qrLink': link,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      _toast("✅ VN template added");
      Navigator.pop(context);
    } catch (e) {
      _toast("Failed: $e");
      if (mounted) {
        setState(() {
          _isUploading = false;
          _status = "";
        });
      }
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add VN Template"),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              enabled: !_isUploading,
              decoration: InputDecoration(
                labelText: "Template title",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isUploading ? null : _pickVideo,
              icon: const Icon(Icons.video_call_outlined),
              label: Text(
                _videoFile == null
                    ? "Pick template video"
                    : "Video: ${_videoFile!.path.split('/').last}",
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isUploading ? null : _pickQr,
              icon: const Icon(Icons.qr_code_2_rounded),
              label: Text(
                _qrFile == null
                    ? "Pick QR image (optional if link given)"
                    : "QR: ${_qrFile!.path.split('/').last}",
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_qrFile != null) ...[
              const SizedBox(height: 10),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(_qrFile!, height: 120, fit: BoxFit.contain),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _linkController,
              enabled: !_isUploading,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: "VN template link (QR will be generated)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isUploading ? null : _save,
              child: _isUploading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(_status,
                            style: const TextStyle(color: Colors.white)),
                      ],
                    )
                  : const Text(
                      "Upload & Save",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

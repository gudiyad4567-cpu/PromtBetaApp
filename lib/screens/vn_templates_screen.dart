import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_colors.dart';
import '../utils/video_helper.dart';
import 'vn_template_detail_screen.dart';

/// Grid of VN templates (Firestore collection: `vn_templates`).
/// Shown on the Home screen when the "VN Templates" chip is selected.
class VnTemplatesList extends StatelessWidget {
  final String searchQuery;
  const VnTemplatesList({super.key, this.searchQuery = ""});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('vn_templates')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryDark),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                "Couldn't load VN templates.\nPlease check your internet connection and try again.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        final q = searchQuery.trim().toLowerCase();
        final docs = (snapshot.data?.docs ?? []).where((doc) {
          if (q.isEmpty) return true;
          final data = doc.data() as Map<String, dynamic>;
          return (data['title'] ?? '').toString().toLowerCase().contains(q);
        }).toList();

        if (docs.isEmpty) {
          return const Center(
            child: Text(
              "No VN templates available.",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.75,
          ),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final String title = (data['title'] ?? 'VN Template').toString();
            final String videoUrl = (data['videoUrl'] ?? '').toString();
            final String qrImageUrl = (data['qrImageUrl'] ?? '').toString();
            final String qrLink = (data['qrLink'] ?? '').toString();
            final String thumbUrl = getVideoThumbnail(videoUrl);

            return GestureDetector(
              onTap: () {
                if (videoUrl.isEmpty) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VnTemplateDetailScreen(
                      title: title,
                      videoUrl: videoUrl,
                      qrImageUrl: qrImageUrl,
                      qrLink: qrLink,
                    ),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: thumbUrl,
                      fit: BoxFit.cover,
                      fadeInDuration: const Duration(milliseconds: 200),
                      placeholder: (context, url) => const _ThumbFallback(),
                      errorWidget: (context, url, error) =>
                          const _ThumbFallback(),
                    ),
                    Container(color: Colors.black.withOpacity(0.12)),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.65),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 8,
                      child: Row(
                        children: [
                          const Icon(Icons.movie_creation_outlined,
                              size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Center(
                      child: Icon(Icons.play_circle_fill,
                          color: Colors.white, size: 46),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          "VN",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ThumbFallback extends StatelessWidget {
  const _ThumbFallback();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.lilac, AppColors.plum],
        ),
      ),
    );
  }
}

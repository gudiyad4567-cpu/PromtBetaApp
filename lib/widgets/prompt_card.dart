import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/like_service.dart';
import '../theme/app_colors.dart';

/// A modern grid tile for an image prompt: full-bleed cached image, a
/// bottom gradient, a "✨ Category" tag, and a tappable like heart with a
/// live count in the corner. Used on the Home grid and the Category grid so
/// both look and behave identically.
class PromptCard extends StatefulWidget {
  final String docId;
  final String imageUrl;
  final String category;
  final int initialLikes;
  final bool locked;
  final VoidCallback onTap;

  const PromptCard({
    super.key,
    required this.docId,
    required this.imageUrl,
    required this.category,
    required this.onTap,
    this.initialLikes = 0,
    this.locked = false,
  });

  @override
  State<PromptCard> createState() => _PromptCardState();
}

class _PromptCardState extends State<PromptCard> {
  late bool _liked;
  late int _count;

  @override
  void initState() {
    super.initState();
    _liked = LikeService.isLiked(widget.docId);
    _count = widget.initialLikes;
  }

  Future<void> _toggleLike() async {
    setState(() {
      _liked = !_liked;
      _count = (_count + (_liked ? 1 : -1)).clamp(0, 1 << 30);
    });
    await LikeService.toggleLike(widget.docId);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.locked
                ? ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Colors.black.withOpacity(0.55),
                      BlendMode.darken,
                    ),
                    child: _image(),
                  )
                : _image(),

            // Bottom gradient for text legibility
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
                    colors: [Colors.transparent, Colors.black.withOpacity(0.68)],
                  ),
                ),
              ),
            ),

            // ✨ Category tag
            Positioned(
              left: 10,
              right: 44,
              bottom: 10,
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 13, color: Colors.white),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Like button
            Positioned(
              right: 6,
              bottom: 6,
              child: GestureDetector(
                onTap: widget.locked ? null : _toggleLike,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _liked ? Icons.favorite : Icons.favorite_border,
                        size: 15,
                        color: _liked ? AppColors.accent : Colors.white,
                      ),
                      if (_count > 0) ...[
                        const SizedBox(width: 3),
                        Text(
                          _formatCount(_count),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            if (widget.locked)
              const Center(child: Icon(Icons.lock, color: Colors.white, size: 30)),
          ],
        ),
      ),
    );
  }

  Widget _image() {
    return CachedNetworkImage(
      imageUrl: widget.imageUrl,
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (context, url) => Container(color: Colors.grey[300]),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[300],
        child: const Center(child: Icon(Icons.broken_image, size: 36)),
      ),
    );
  }

  static String _formatCount(int n) {
    if (n >= 1000000) return "${(n / 1000000).toStringAsFixed(1)}M";
    if (n >= 1000) return "${(n / 1000).toStringAsFixed(1)}K";
    return "$n";
  }
}

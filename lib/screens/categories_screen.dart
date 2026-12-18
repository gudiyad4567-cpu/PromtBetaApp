import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../data/categories.dart';
import '../data/category_images.dart';
import '../theme/ui_colors.dart';
import 'category_prompts_screen.dart';

/// Categories grid: photo tile, white icon chip (top-left), name (bottom-left).
/// Tapping a tile opens that category's prompts.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  /// Icon for every category (unknown / future categories get a sparkle).
  static IconData iconFor(String category) {
    switch (category) {
      case "Trending":
        return Icons.local_fire_department_rounded;
      case "Girls":
        return Icons.face_3_rounded;
      case "Boys":
        return Icons.person_rounded;
      case "Couple":
        return Icons.favorite_rounded;
      case "Cinematic":
        return Icons.movie_rounded;
      case "Bikes":
        return Icons.two_wheeler_rounded;
      case "God":
        return Icons.self_improvement_rounded;
      case "Travel":
        return Icons.flight_rounded;
      case "Birthday":
        return Icons.cake_rounded;
      case "Kids":
        return Icons.child_care_rounded;
      case "Wedding":
        return Icons.celebration_rounded;
      case "Vote Banner":
        return Icons.how_to_vote_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = promptCategories.where((c) => c != "All").toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/app_logo.png', width: 44, height: 44),
            const SizedBox(width: 10),
            const Text(
              "Categories",
              style: TextStyle(
                color: UiColors.primaryDark,
                fontWeight: FontWeight.w900,
                fontSize: 30,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        toolbarHeight: 72,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.2,
        ),
        itemCount: cats.length,
        itemBuilder: (context, index) {
          final cat = cats[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CategoryPromptsScreen(category: cat),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: categoryBackgroundImage(cat),
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: UiColors.primaryLight),
                    errorWidget: (context, url, error) =>
                        Container(color: UiColors.primaryLight),
                  ),
                  // Dark gradient so the white name is always readable
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.05),
                          Colors.black.withOpacity(0.62),
                        ],
                      ),
                    ),
                  ),
                  // Icon chip (top-left)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      width: 28 * 2,
                      height: 28 * 2,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        iconFor(cat),
                        size: 24,
                        color: UiColors.primaryDark,
                      ),
                    ),
                  ),
                  // Name (bottom-left)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Text(
                      cat,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

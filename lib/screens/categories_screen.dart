import 'package:flutter/material.dart';
import '../data/categories.dart';
import '../data/category_images.dart';
import '../theme/app_colors.dart';
import 'category_prompts_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cats = promptCategories.where((c) => c != "All").toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Prompt Categories"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
          ),
          itemCount: cats.length,
          itemBuilder: (context, index) {
            final cat = cats[index];
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CategoryPromptsScreen(category: cat)),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      categoryBackgroundImage(cat),
                      fit: BoxFit.cover,
                      // While the photo is loading, show a violet-tinted
                      // placeholder instead of a plain white flash — keeps
                      // the card branded even before the image arrives.
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(color: AppColors.primaryLight);
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          Container(color: AppColors.primaryLight),
                    ),
                    // Violet-tinted overlay so every card reads as part of
                    // the same 2-color theme, regardless of the photo —
                    // stronger opacity so the brand tint always shows and
                    // the label stays readable, even on bright photos or
                    // the placeholder background.
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
  AppColors.primaryDark.withOpacity(0.15),   // <- bahut halka (15%)
  AppColors.plum.withOpacity(0.75),
],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_awesome, size: 15, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              cat,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
import '../theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../data/categories.dart';
import '../widgets/prompt_card.dart';
import 'prompt_detail_screen.dart';
import 'video_preview_screen.dart';
import '../utils/video_helper.dart';
import '../services/ad_service.dart';
import 'vn_templates_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _contentType = "image"; // image | ads | video
  String _selectedCategory = "All";
  String _searchQuery = "";

  void _openCategoryPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final cats = promptCategories;
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const Text(
                    "Select Category",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: GridView.builder(
                      controller: scrollController,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.6,
                      ),
                      itemCount: cats.length,
                      itemBuilder: (context, index) {
                        final cat = cats[index];
                        final selected = cat == _selectedCategory;
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            setState(() {
                              _contentType = "image";
                              _selectedCategory = cat;
                            });
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: selected
                                  ? const LinearGradient(
                                      colors: [AppColors.primary, AppColors.primaryDark],
                                    )
                                  : null,
                              color: selected ? null : AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              cat,
                              style: TextStyle(
                                color: selected ? Colors.white : AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _typeChip(
    String label,
    IconData icon,
    VoidCallback onTap,
    bool selected,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: selected ? Colors.white : AppColors.primaryDark),
            const SizedBox(width: 4),
            Text(label),
          ],
        ),
        selected: selected,
        selectedColor: AppColors.primaryDark,
        backgroundColor: AppColors.primaryLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide.none,
        ),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.primaryDark,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/app_logo.png', width: 36, height: 36),
            const SizedBox(width: 8),
            const Text(
              "Prompt Beta",
              style: TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w900,
                fontSize: 24,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 24,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              onChanged: (val) =>
                  setState(() => _searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: "Search prompts..",
                prefixIcon: Icon(Icons.search, color: AppColors.primary),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _typeChip("All", Icons.grid_view_rounded, () {
                    setState(() {
                      _contentType = "image";
                      _selectedCategory = "All";
                    });
                    _openCategoryPicker();
                  }, _contentType == "image"),
                  _typeChip(
                    "Ads",
                    Icons.campaign_outlined,
                    () => setState(() => _contentType = "ads"),
                    _contentType == "ads",
                  ),
                  _typeChip(
                    "Video",
                    Icons.videocam_outlined,
                    () => setState(() => _contentType = "video"),
                    _contentType == "video",
                  ),
                  _typeChip(
                    "VN Templates",
                    Icons.movie_creation_outlined,
                    () => setState(() => _contentType = "vn"),
                    _contentType == "vn",
                  ),
                  ...promptCategories
                      .where((c) => c != "All")
                      .map(
                        (cat) => _typeChip(
                          cat,
                          Icons.label_outline,
                          () => setState(() {
                            _contentType = "image";
                            _selectedCategory = cat;
                          }),
                          _contentType == "image" &&
                              _selectedCategory == cat,
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _contentType == "vn"
                  ? VnTemplatesList(searchQuery: _searchQuery)
                  : StreamBuilder<DocumentSnapshot>(
                stream: currentUser != null
                    ? FirebaseFirestore.instance
                        .collection('users')
                        .doc(currentUser.uid)
                        .snapshots()
                    : const Stream.empty(),
                builder: (context, userSnap) {
                  bool isPremiumUser = false;
                  if (userSnap.hasData && userSnap.data!.exists) {
                    final data =
                        userSnap.data!.data() as Map<String, dynamic>;
                    final Timestamp? until = data['premiumUntil'];
                    if (until != null &&
                        until.toDate().isAfter(DateTime.now())) {
                      isPremiumUser = true;
                    }
                  }

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('prompts')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryDark,
                          ),
                        );
                      }
                      if (!snapshot.hasData) return const SizedBox();

                      final docs = snapshot.data!.docs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final String type = data['type'] ?? 'image';
                        if (type != _contentType) return false;

                        if (_contentType != "ads" &&
                            _selectedCategory != "All") {
                          if ((data['category'] ?? '') !=
                              _selectedCategory) {
                            return false;
                          }
                        }

                        if (_searchQuery.isNotEmpty) {
                          return (data['prompt'] ?? '')
                              .toString()
                              .toLowerCase()
                              .contains(_searchQuery);
                        }
                        return true;
                      }).toList();

                      if (docs.isEmpty) {
                        return Center(
                          child: Text(
                            "No ${_contentType == 'image' ? 'prompts' : _contentType} available.",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        );
                      }

                      return GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.75,
                        ),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final String imageUrl = data['imageUrl'] ?? '';
                          final String videoUrl = data['videoUrl'] ?? '';
                          final String promptText = data['prompt'] ?? '';
                          final String category =
                              data['category'] ?? 'General';
                          final int likeCount = data['likes'] ?? 0;
                          final bool isPremiumPrompt =
                              data['isPremium'] == true;
                          final bool locked =
                              isPremiumPrompt && !isPremiumUser;

                          if (_contentType == "video") {
                            final thumbUrl = getVideoThumbnail(videoUrl);
                            return GestureDetector(
                              onTap: () {
                                if (locked) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "🔒 Claim a gift code to unlock premium videos",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        VideoPreviewScreen(
                                      videoUrl: videoUrl,
                                      caption: promptText,
                                      category: category,
                                    ),
                                  ),
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    locked
                                        ? ColorFiltered(
                                            colorFilter: ColorFilter.mode(
                                              Colors.black.withOpacity(0.55),
                                              BlendMode.darken,
                                            ),
                                            child: CachedNetworkImage(
                                              imageUrl: thumbUrl,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) =>
                                                  const DecoratedBox(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      AppColors.lilac,
                                                      AppColors.plum,
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      const DecoratedBox(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      AppColors.lilac,
                                                      AppColors.plum,
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )
                                        : CachedNetworkImage(
                                            imageUrl: thumbUrl,
                                            fit: BoxFit.cover,
                                            fadeInDuration:
                                                const Duration(milliseconds: 200),
                                            placeholder: (context, url) =>
                                                const DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    AppColors.lilac,
                                                    AppColors.plum,
                                                  ],
                                                ),
                                              ),
                                            ),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    AppColors.lilac,
                                                    AppColors.plum,
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                    if (!locked)
                                      Container(
                                        color:
                                            Colors.black.withOpacity(0.15),
                                      ),
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        height: 56,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withOpacity(0.6),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 10,
                                      bottom: 8,
                                      right: 10,
                                      child: Row(
                                        children: [
                                          const Icon(Icons.auto_awesome,
                                              size: 13, color: Colors.white),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              category,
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
                                    Center(
                                      child: Icon(
                                        locked
                                            ? Icons.lock
                                            : Icons.play_circle_fill,
                                        color: Colors.white,
                                        size: locked ? 32 : 48,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return PromptCard(
                            docId: doc.id,
                            imageUrl: imageUrl,
                            category: category,
                            initialLikes: likeCount,
                            locked: locked,
                            onTap: () {
                              if (locked) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "🔒 Claim a gift code to unlock premium prompts",
                                    ),
                                  ),
                                );
                                return;
                              }

                              // Skippable interstitial ad first, then the prompt opens.
                              AdService.instance.showThen(context, () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PromptDetailScreen(
                                      docId: doc.id,
                                      imageUrl: imageUrl,
                                      promptText: promptText,
                                      category: category,
                                      initialLikes: likeCount,
                                    ),
                                  ),
                                );
                              });
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

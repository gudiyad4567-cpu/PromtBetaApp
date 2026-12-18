import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/ui_colors.dart';
import '../data/categories.dart';
import '../widgets/prompt_card.dart';
import '../services/ad_service.dart';
import '../utils/video_helper.dart';
import 'prompt_detail_screen.dart';
import 'video_preview_screen.dart';
import 'vn_templates_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _contentType = "image"; // image | ads | video | vn
  String _selectedCategory = "All";
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    // Start AdMob in the background (safe to call many times, never throws).
    AdService.instance.init();
  }

  // ---------------------------------------------------------------- chips

  Widget _chipShell({
    required Widget child,
    required bool selected,
    required bool isDark,
  }) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: selected
            ? UiColors.primaryDark
            : (isDark ? UiColors.darkSurface : Colors.white),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: selected
              ? UiColors.primaryDark
              : (isDark ? Colors.white24 : UiColors.border),
          width: 1.3,
        ),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }

  Widget _typeChip(String label, String type, bool isDark) {
    final bool selected = _contentType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () => setState(() => _contentType = type),
        child: _chipShell(
          selected: selected,
          isDark: isDark,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: selected
                  ? Colors.white
                  : (isDark ? Colors.white : UiColors.slateText),
            ),
          ),
        ),
      ),
    );
  }

  /// "All ▾" chip — opens a dropdown list of categories.
  Widget _categoryChip(bool isDark) {
    final bool selected = _contentType == "image";
    final Color textColor = selected
        ? Colors.white
        : (isDark ? Colors.white : UiColors.slateText);

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: PopupMenuButton<String>(
        offset: const Offset(0, 46),
        color: isDark ? UiColors.darkSurface : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        constraints: const BoxConstraints(minWidth: 190, maxHeight: 400),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        onSelected: (cat) {
          setState(() {
            _contentType = "image";
            _selectedCategory = cat;
          });
        },
        itemBuilder: (context) {
          return promptCategories.map((cat) {
            final bool isSel = selected && cat == _selectedCategory;
            return PopupMenuItem<String>(
              value: cat,
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      cat,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                        color: isSel
                            ? UiColors.primaryDark
                            : (isDark ? Colors.white : UiColors.slateText),
                      ),
                    ),
                  ),
                  if (isSel)
                    const Icon(Icons.check, size: 20, color: UiColors.primaryDark),
                ],
              ),
            );
          }).toList();
        },
        child: _chipShell(
          selected: selected,
          isDark: isDark,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _selectedCategory,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.arrow_drop_down, size: 22, color: textColor),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------- video tile

  Widget _videoTile({
    required BuildContext context,
    required String videoUrl,
    required String promptText,
    required String category,
    required bool locked,
  }) {
    const fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [UiColors.lilac, UiColors.plum]),
      ),
    );

    Widget thumb = CachedNetworkImage(
      imageUrl: getVideoThumbnail(videoUrl),
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (context, url) => fallback,
      errorWidget: (context, url, error) => fallback,
    );
    if (locked) {
      thumb = ColorFiltered(
        colorFilter: ColorFilter.mode(
          Colors.black.withOpacity(0.55),
          BlendMode.darken,
        ),
        child: thumb,
      );
    }

    return GestureDetector(
      onTap: () {
        if (locked) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("🔒 Claim a gift code to unlock premium videos"),
            ),
          );
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPreviewScreen(
              videoUrl: videoUrl,
              caption: promptText,
              category: category,
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            thumb,
            if (!locked) Container(color: Colors.black.withOpacity(0.12)),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.65)],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Text(
                category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
            ),
            Center(
              child: locked
                  ? const Icon(Icons.lock, color: Colors.white, size: 34)
                  : Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: Colors.black, size: 36),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/app_logo.png', width: 44, height: 44),
            const SizedBox(width: 10),
            const Text(
              "Prompt Beta",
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
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Column(
          children: [
            // ---- Search ----
            TextField(
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                hintText: "Search prompts..",
                hintStyle: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 19,
                ),
                prefixIcon: const Icon(Icons.search,
                    color: UiColors.primaryDark, size: 30),
                filled: true,
                fillColor: isDark ? UiColors.darkSurface : Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(40),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white24 : UiColors.border,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(40),
                  borderSide:
                      const BorderSide(color: UiColors.primaryDark, width: 1.5),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // ---- Chips: All ▾ | Ads | Video | VN Templates ----
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _categoryChip(isDark),
                  _typeChip("Ads", "ads", isDark),
                  _typeChip("Video", "video", isDark),
                  _typeChip("VN Templates", "vn", isDark),
                ],
              ),
            ),

            const SizedBox(height: 12),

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
                                  color: UiColors.primaryDark,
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
                              padding: const EdgeInsets.only(bottom: 12),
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
                                  return _videoTile(
                                    context: context,
                                    videoUrl: videoUrl,
                                    promptText: promptText,
                                    category: category,
                                    locked: locked,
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
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "🔒 Claim a gift code to unlock premium prompts",
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    // Skippable interstitial ad first,
                                    // then the prompt opens.
                                    AdService.instance.showThen(context, () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              PromptDetailScreen(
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

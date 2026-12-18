import '../theme/ui_colors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/prompt_card.dart';
import 'prompt_detail_screen.dart';
import '../services/ad_service.dart';

class CategoryPromptsScreen extends StatelessWidget {
  final String category;
  const CategoryPromptsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          category,
          style: const TextStyle(
            color: UiColors.primaryDark,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: currentUser != null
            ? FirebaseFirestore.instance.collection('users').doc(currentUser.uid).snapshots()
            : const Stream.empty(),
        builder: (context, userSnap) {
          bool isPremiumUser = false;
          if (userSnap.hasData && userSnap.data!.exists) {
            final data = userSnap.data!.data() as Map<String, dynamic>;
            final Timestamp? until = data['premiumUntil'];
            if (until != null && until.toDate().isAfter(DateTime.now())) {
              isPremiumUser = true;
            }
          }

          // Client-side filter (not a Firestore composite query) — avoids
          // needing a Firestore index and mirrors the Home screen's approach.
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('prompts')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: UiColors.primaryDark));
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      "Couldn't load prompts.\n${snapshot.error}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Center(child: Text("No prompts in this category yet.", style: TextStyle(color: Colors.grey)));
              }

              final docs = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return (data['category'] ?? '') == category &&
                    (data['type'] ?? 'image') == 'image';
              }).toList();

              if (docs.isEmpty) {
                return const Center(child: Text("No prompts in this category yet.", style: TextStyle(color: Colors.grey)));
              }

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.75,
                ),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  var data = doc.data() as Map<String, dynamic>;
                  String imageUrl = data['imageUrl'] ?? '';
                  String promptText = data['prompt'] ?? '';
                  int likeCount = data['likes'] ?? 0;
                  bool isPremiumPrompt = data['isPremium'] == true;
                  bool locked = isPremiumPrompt && !isPremiumUser;

                  return PromptCard(
                    docId: doc.id,
                    imageUrl: imageUrl,
                    category: category,
                    initialLikes: likeCount,
                    locked: locked,
                    onTap: () {
                      if (locked) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("🔒 Claim a gift code to unlock premium prompts")),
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
    );
  }
}

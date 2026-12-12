import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks which prompts THIS device has liked (stored locally, so no login
/// is needed) and keeps a shared "likes" counter on each prompt document in
/// Firestore in sync, so everyone sees the same count.
class LikeService {
  static const _prefKey = 'liked_prompt_ids';
  static Set<String> _likedIds = {};
  static bool _loaded = false;

  /// Call once at app startup (before the first screen that shows like
  /// buttons) so `isLiked` can answer instantly/synchronously afterwards.
  static Future<void> init() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _likedIds = (prefs.getStringList(_prefKey) ?? []).toSet();
    _loaded = true;
  }

  static bool isLiked(String docId) => _likedIds.contains(docId);

  /// Toggles the like for [docId]: updates the local cache immediately and
  /// nudges the shared Firestore counter up/down. Returns the new state.
  static Future<bool> toggleLike(String docId) async {
    final nowLiked = !_likedIds.contains(docId);

    if (nowLiked) {
      _likedIds.add(docId);
    } else {
      _likedIds.remove(docId);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefKey, _likedIds.toList());

    // Fire-and-forget — the UI already reflects the change optimistically,
    // this just keeps the shared count correct for everyone else.
    FirebaseFirestore.instance
        .collection('prompts')
        .doc(docId)
        .update({'likes': FieldValue.increment(nowLiked ? 1 : -1)})
        .catchError((_) {});

    return nowLiked;
  }
}

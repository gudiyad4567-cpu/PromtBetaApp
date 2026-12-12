import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_colors.dart';
import 'about_screen.dart';
import 'settings_screen.dart';
import 'how_to_use_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  final TextEditingController _giftController = TextEditingController();
  bool _isClaiming = false;

  @override
  void dispose() {
    _giftController.dispose();
    super.dispose();
  }

  Future<void> _claimGift() async {
    final rawCode = _giftController.text.trim();
    if (rawCode.isEmpty) return;

    final code = rawCode.toUpperCase();
    setState(() => _isClaiming = true);
    try {
      final giftRef =
          FirebaseFirestore.instance.collection('gifts').doc(code);
      final giftSnap = await giftRef.get();

      if (!giftSnap.exists) {
        _showMsg("Invalid or expired gift code.");
        return;
      }

      final giftData = giftSnap.data() as Map<String, dynamic>;
      if (giftData['used'] == true) {
        _showMsg("This gift code is already used");
        return;
      }

      final int days = giftData['premiumDays'] ?? 30;
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid);
      final userSnap = await userRef.get();

      DateTime base = DateTime.now();
      if (userSnap.exists) {
        final data = userSnap.data() as Map<String, dynamic>;
        final Timestamp? existing = data['premiumUntil'];
        if (existing != null && existing.toDate().isAfter(base)) {
          base = existing.toDate();
        }
      }

      final newExpiry = base.add(Duration(days: days));

      await userRef.set(
        {'premiumUntil': Timestamp.fromDate(newExpiry)},
        SetOptions(merge: true),
      );
      await giftRef.update({
        'used': true,
        'usedBy': widget.user.uid,
        'usedAt': FieldValue.serverTimestamp(),
      });

      _giftController.clear();
      _showMsg("🎉 Premium unlocked for $days days!");
    } catch (e) {
      _showMsg("Something went wrong. Try again.");
    } finally {
      if (mounted) setState(() => _isClaiming = false);
    }
  }

  void _showMsg(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg =
        isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade100;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor =
        isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    final String referralCode =
        "PV${widget.user.uid.substring(0, 6).toUpperCase()}";

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 12),

                // Gift Claim Card
                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(widget.user.uid)
                      .snapshots(),
                  builder: (context, snap) {
                    bool isPremium = false;
                    String? expiryText;
                    if (snap.hasData && snap.data!.exists) {
                      final data =
                          snap.data!.data() as Map<String, dynamic>;
                      final Timestamp? until = data['premiumUntil'];
                      if (until != null &&
                          until.toDate().isAfter(DateTime.now())) {
                        isPremium = true;
                        expiryText =
                            "${until.toDate().day}/${until.toDate().month}/${until.toDate().year}";
                      }
                    }

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isPremium
                            ? AppColors.accentGold.withOpacity(0.12)
                            : cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isPremium
                              ? AppColors.accentGold
                              : (isDark
                                  ? Colors.white12
                                  : Colors.grey.shade300),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.workspace_premium,
                                color: isPremium
                                    ? AppColors.accentGold
                                    : subTextColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isPremium
                                    ? "Premium Active till $expiryText"
                                    : "Redeem Gift Code",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isPremium
                                      ? AppColors.accentGold
                                      : textColor,
                                ),
                              ),
                            ],
                          ),
                          if (!isPremium) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _giftController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    style: TextStyle(
                                      color: textColor,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Enter Gift Code",
                                      hintStyle: TextStyle(
                                        color: subTextColor,
                                      ),
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _isClaiming
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : ElevatedButton(
                                        style:
                                            ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.primary,
                                        ),
                                        onPressed: _claimGift,
                                        child: const Text(
                                          "Claim",
                                          style: TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Rate / Share / About
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.menu_book_outlined,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          "How to Use",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        subtitle: Text(
                          "Open, copy & use prompts — step by step",
                          style: TextStyle(
                            fontSize: 12,
                            color: subTextColor,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: subTextColor,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const HowToUseScreen(),
                            ),
                          );
                        },
                      ),
                      Divider(
                        height: 1,
                        color: isDark
                            ? Colors.white12
                            : Colors.grey.shade300,
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.star_rate_rounded,
                          color: AppColors.accentGold,
                        ),
                        title: Text(
                          "Rate Us on Play Store",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        subtitle: Text(
                          "Your review helps us grow!",
                          style: TextStyle(
                            fontSize: 12,
                            color: subTextColor,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: subTextColor,
                        ),
                        onTap: () async {
                          final Uri uri = Uri.parse(
                            "https://play.google.com/store/apps/details?id=com.anik.promptverse",
                          );
                          if (!await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          )) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Could not open Play Store",
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                      Divider(
                        height: 1,
                        color: isDark
                            ? Colors.white12
                            : Colors.grey.shade300,
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.share_outlined,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          "Share App",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        subtitle: Text(
                          "Invite friends to PromptVerse",
                          style: TextStyle(
                            fontSize: 12,
                            color: subTextColor,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: subTextColor,
                        ),
                        onTap: () {
                          Share.share(
                            "Check out PromptVerse — Ready-to-use AI prompts! https://play.google.com/store/apps/details?id=com.anik.promptverse",
                          );
                        },
                      ),
                      Divider(
                        height: 1,
                        color: isDark
                            ? Colors.white12
                            : Colors.grey.shade300,
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          "About App",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        subtitle: Text(
                          "What we do & who built it",
                          style: TextStyle(
                            fontSize: 12,
                            color: subTextColor,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: subTextColor,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AboutScreen(),
                            ),
                          );
                        },
                      ),
                      Divider(
                        height: 1,
                        color: isDark
                            ? Colors.white12
                            : Colors.grey.shade300,
                      ),
                      ListTile(
                        leading: Icon(
                          Icons.settings_outlined,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          "Settings",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        subtitle: Text(
                          "Manage app theme and account settings",
                          style: TextStyle(
                            fontSize: 12,
                            color: subTextColor,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: subTextColor,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SettingsScreen(user: widget.user),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Push Notifications stays on Profile screen.
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SwitchListTile(
                    activeColor: AppColors.primary,
                    title: Text(
                      "Push Notifications",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    subtitle: Text(
                      "Get updates about new prompts",
                      style: TextStyle(
                        fontSize: 12,
                        color: subTextColor,
                      ),
                    ),
                    secondary: Icon(
                      Icons.notifications_active_outlined,
                      color: AppColors.primary,
                    ),
                    value: _notificationsEnabled,
                    onChanged: (val) {
                      setState(() => _notificationsEnabled = val);
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // Referral Card — moved to bottom, background made
                // transparent (no more heavy purple gradient).
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white12
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.card_giftcard,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Refer & Earn",
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Invite friends and unlock rewards!",
                        style: TextStyle(
                          color: subTextColor,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark
                                ? Colors.white12
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              referralCode,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                color: textColor,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: referralCode),
                                );
                                _showMsg("Referral code copied!");
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.copy,
                                    size: 18,
                                    color: AppColors.primaryDark,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Copy",
                                    style: TextStyle(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
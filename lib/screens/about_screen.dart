import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import 'legal_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String appVersion = "1.0.2";

  Future<void> _launchUrl(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open link")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color textColor = isDark ? Colors.white : AppColors.slateText;
    final Color subTextColor = isDark ? Colors.grey.shade400 : AppColors.slateMuted;
    final Color cardBg = isDark ? AppColors.darkSurface : Colors.white;
    final Color borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.primaryDark,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.info_outline, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text(
              "About",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.primaryDark,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
          child: Column(
            children: [
              // ------------------------------------------------ HERO
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 26),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryDeep],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withOpacity(0.35),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Image.asset('assets/app_logo.png', fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "PromptVerse",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Ready-to-Use AI Prompts",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.82),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "Version $appVersion",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ------------------------------------------------ ABOUT
              _SectionCard(
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                icon: Icons.auto_awesome,
                iconColor: AppColors.primaryDark,
                title: "About PromptVerse",
                child: Column(
                  children: [
                    _InfoPoint(
                      text:
                          "PromptVerse gives you ready-to-use, high-quality AI prompts for image generation across Gemini, ChatGPT, and other AI tools.",
                      textColor: textColor,
                    ),
                    _InfoPoint(
                      text:
                          "Browse trending, viral, and category-wise prompts — from portraits to cinematic art — all copy-paste ready.",
                      textColor: textColor,
                    ),
                    _InfoPoint(
                      text:
                          "Get VN video templates with their QR code and download both in one tap.",
                      textColor: textColor,
                    ),
                    _InfoPoint(
                      text:
                          "Unlock exclusive premium prompts through our gift & referral rewards system.",
                      textColor: textColor,
                    ),
                    _InfoPoint(
                      text:
                          "New prompts are added regularly, with instant notifications so you never miss a trending idea.",
                      textColor: textColor,
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ------------------------------------------------ MISSION
              _SectionCard(
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                icon: Icons.flag_outlined,
                iconColor: AppColors.primaryDark,
                title: "Our Mission",
                child: Text(
                  "We believe great AI results start with a great prompt. PromptVerse exists to remove the guesswork — handing you tested, high-performing prompts so you can go from idea to image in seconds, not hours of trial and error.",
                  style: TextStyle(fontSize: 13.5, height: 1.55, color: textColor),
                ),
              ),

              const SizedBox(height: 14),

              // ------------------------------------------------ FEATURES
              _SectionCard(
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                icon: Icons.star_outline_rounded,
                iconColor: AppColors.accent,
                title: "Key Features",
                child: Column(
                  children: [
                    _FeatureRow(
                      icon: Icons.collections_bookmark_outlined,
                      title: "Curated Prompt Library",
                      text: "Hundreds of tested prompts across styles, moods, and use cases.",
                      textColor: textColor,
                      subColor: subTextColor,
                    ),
                    _FeatureRow(
                      icon: Icons.touch_app_outlined,
                      title: "One-Tap Copy & Direct Open",
                      text: "Get your prompt into any AI app instantly.",
                      textColor: textColor,
                      subColor: subTextColor,
                    ),
                    _FeatureRow(
                      icon: Icons.movie_creation_outlined,
                      title: "VN Templates",
                      text: "Template video with its QR — download both to your gallery.",
                      textColor: textColor,
                      subColor: subTextColor,
                    ),
                    _FeatureRow(
                      icon: Icons.group_add_outlined,
                      title: "Referral Rewards",
                      text: "Invite friends and unlock premium perks together.",
                      textColor: textColor,
                      subColor: subTextColor,
                    ),
                    _FeatureRow(
                      icon: Icons.card_giftcard_outlined,
                      title: "Gift Code Redemption",
                      text: "Claim premium access instantly with a valid code.",
                      textColor: textColor,
                      subColor: subTextColor,
                    ),
                    _FeatureRow(
                      icon: Icons.update_rounded,
                      title: "Regular Updates",
                      text: "Fresh, trending prompts added on an ongoing basis.",
                      textColor: textColor,
                      subColor: subTextColor,
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ------------------------------------------------ WHY
              _SectionCard(
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                icon: Icons.auto_awesome_outlined,
                iconColor: AppColors.primaryDark,
                title: "Why PromptVerse?",
                child: Text(
                  "Unlike scattered prompt lists across forums and social media, PromptVerse organizes everything in one clean, searchable place — reviewed for quality and kept fresh with regular additions, so you always know what you're pasting is worth your time.",
                  style: TextStyle(fontSize: 13.5, height: 1.55, color: textColor),
                ),
              ),

              const SizedBox(height: 14),

              // ------------------------------------------------ PRIVACY
              _SectionCard(
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                icon: Icons.shield_outlined,
                iconColor: AppColors.primaryDark,
                title: "Your Privacy",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "We only collect what's needed to run your account and premium features — nothing more. Your data is never sold to third parties. The app is supported by ads from Google AdMob.",
                      style: TextStyle(fontSize: 13.5, height: 1.55, color: textColor),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: _legalButtonStyle(),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const LegalScreen(doc: LegalDoc.privacy),
                              ),
                            ),
                            child: const Text("Privacy Policy"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            style: _legalButtonStyle(),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const LegalScreen(doc: LegalDoc.terms),
                              ),
                            ),
                            child: const Text("Terms of Service"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ------------------------------------------------ CONTACT
              _SectionCard(
                cardBg: cardBg,
                borderColor: borderColor,
                textColor: textColor,
                icon: Icons.mail_outline_rounded,
                iconColor: AppColors.accent,
                title: "Contact & Support",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Have feedback, found a bug, or need help with your account? We're happy to help.",
                      style: TextStyle(fontSize: 13.5, height: 1.55, color: textColor),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _launchUrl(context, "mailto:support@promptverse.app"),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.email_outlined, size: 16, color: AppColors.primaryDark),
                            SizedBox(width: 8),
                            Text(
                              "support@promptverse.app",
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ------------------------------------------------ CEO + signature
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "CEO",
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                          color: subTextColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Image.asset(
                        "assets/signature.png",
                        height: 70,
                        width: 160,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Mr. Anik Kesharwani",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Founder & CEO, PromptVerse",
                        style: TextStyle(fontSize: 11.5, color: subTextColor),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "© ${DateTime.now().year} PromptVerse. All rights reserved.",
                style: TextStyle(fontSize: 11.5, color: subTextColor),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  ButtonStyle _legalButtonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.primaryDark,
      side: BorderSide(color: AppColors.primaryDark.withOpacity(0.4)),
      padding: const EdgeInsets.symmetric(vertical: 12),
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _InfoPoint extends StatelessWidget {
  final String text;
  final Color textColor;
  final bool isLast;

  const _InfoPoint({
    required this.text,
    required this.textColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.check_circle, size: 15, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13.5, height: 1.45, color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Color textColor;
  final Color subColor;
  final bool isLast;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.text,
    required this.textColor,
    required this.subColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryDark.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: TextStyle(fontSize: 12.5, height: 1.4, color: subColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

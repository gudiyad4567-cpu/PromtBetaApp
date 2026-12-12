import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Which legal document to show.
enum LegalDoc { privacy, terms }

class _Section {
  final String heading;
  final List<String> paragraphs;
  final List<String> bullets;
  const _Section(this.heading, {this.paragraphs = const [], this.bullets = const []});
}

const String _supportEmail = "support@promptverse.app";
const String _lastUpdated = "December 12, 2026";

/// In-app Privacy Policy & Terms of Service (plain text — no web links needed).
class LegalScreen extends StatelessWidget {
  final LegalDoc doc;
  const LegalScreen({super.key, required this.doc});

  bool get _isPrivacy => doc == LegalDoc.privacy;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : AppColors.slateText;
    final Color subColor = isDark ? Colors.grey.shade400 : AppColors.slateMuted;
    final sections = _isPrivacy ? _privacySections : _termsSections;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isPrivacy ? "Privacy Policy" : "Terms of Service",
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primaryDeep],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _isPrivacy ? Icons.shield_outlined : Icons.description_outlined,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "PromptVerse (Prompt Beta)",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "Last updated: $_lastUpdated",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            for (int i = 0; i < sections.length; i++)
              _SectionView(
                index: i + 1,
                section: sections[i],
                textColor: textColor,
                subColor: subColor,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionView extends StatelessWidget {
  final int index;
  final _Section section;
  final Color textColor;
  final Color subColor;

  const _SectionView({
    required this.index,
    required this.section,
    required this.textColor,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$index. ${section.heading}",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8),
          for (final p in section.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                p,
                style: TextStyle(fontSize: 14, height: 1.55, color: textColor),
              ),
            ),
          for (final b in section.bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 6, left: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      b,
                      style: TextStyle(fontSize: 14, height: 1.5, color: textColor),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// =============================================================================
//  PRIVACY POLICY TEXT
// =============================================================================
const List<_Section> _privacySections = [
  _Section(
    "Introduction",
    paragraphs: [
      "PromptVerse (also shown as \"Prompt Beta\") provides ready-to-use AI prompts, prompt videos and VN templates. This Privacy Policy explains what information the app collects, how it is used, and the choices you have. By using the app you agree to this policy.",
    ],
  ),
  _Section(
    "Information We Collect",
    paragraphs: ["We keep data collection to what is needed to run the app:"],
    bullets: [
      "Account information: if you sign in with Google, we receive your name, email address and profile photo from your Google account. If you continue as a guest, an anonymous account ID is created for you.",
      "App activity: prompts you like, your premium / gift-code status, referral activity and your theme preference.",
      "Device and usage data: device identifiers, device model, OS version, app version and crash/diagnostic information, collected through Firebase and our notification service.",
      "Advertising data: Google AdMob may collect your device's advertising ID, IP address and basic device information to show and measure ads.",
      "Prompts you copy are placed on your device clipboard only. We do not read your clipboard.",
    ],
  ),
  _Section(
    "How We Use Your Information",
    bullets: [
      "To create and maintain your account and sign you in.",
      "To provide features such as likes, premium prompts, gift codes and referral rewards.",
      "To send push notifications about new prompts (you can turn these off in your phone settings).",
      "To show advertisements, which help keep the app free.",
      "To improve performance, fix bugs and keep the app secure.",
      "To respond to your support requests.",
    ],
  ),
  _Section(
    "Advertising (Google AdMob)",
    paragraphs: [
      "The app shows ads provided by Google AdMob. AdMob may use your advertising ID and similar data to show ads and measure their performance. Ads may be personalised or non-personalised depending on your device settings.",
      "You can reset your advertising ID or opt out of ad personalisation at any time on your Android phone: Settings > Google > Ads. You can read how Google uses data from apps that use its services in Google's own privacy policy.",
    ],
  ),
  _Section(
    "Third-Party Services",
    paragraphs: ["The app uses trusted third-party services that process data on our behalf:"],
    bullets: [
      "Google Firebase (Authentication, Cloud Firestore) — accounts and app data.",
      "Google Sign-In — optional sign-in with your Google account.",
      "Google AdMob — advertising.",
      "OneSignal — push notifications.",
      "Cloudinary — hosting of images, videos and QR images shown in the app.",
    ],
  ),
  _Section(
    "Saving Files to Your Phone",
    paragraphs: [
      "When you use the download option for a VN template, the video and QR image are saved to your phone's gallery. On some Android versions the app asks for gallery/storage permission for this. The files stay on your device; we do not upload them anywhere.",
    ],
  ),
  _Section(
    "Data Sharing",
    paragraphs: [
      "We do not sell your personal information. We share data only with the service providers listed above, to operate the app, or when required by law.",
    ],
  ),
  _Section(
    "Data Retention and Deletion",
    paragraphs: [
      "We keep your data for as long as your account is active or as needed to provide the app. To request deletion of your account and data, email us at $_supportEmail from the email address linked to your account, and we will process your request within a reasonable time.",
    ],
  ),
  _Section(
    "Security",
    paragraphs: [
      "We use industry-standard services such as Firebase to protect your data. No method of transmission or storage is 100% secure, so we cannot guarantee absolute security.",
    ],
  ),
  _Section(
    "Children's Privacy",
    paragraphs: [
      "The app is not directed to children under 13, and we do not knowingly collect personal information from them. If you believe a child has given us personal information, contact us and we will delete it.",
    ],
  ),
  _Section(
    "Changes to This Policy",
    paragraphs: [
      "We may update this Privacy Policy from time to time. The \"Last updated\" date at the top shows when it was last changed. Continued use of the app after an update means you accept the new policy.",
    ],
  ),
  _Section(
    "Contact Us",
    paragraphs: [
      "Questions about this policy? Email us at $_supportEmail.",
    ],
  ),
];

// =============================================================================
//  TERMS OF SERVICE TEXT
// =============================================================================
const List<_Section> _termsSections = [
  _Section(
    "Acceptance of Terms",
    paragraphs: [
      "By downloading or using PromptVerse (\"Prompt Beta\", the \"App\"), you agree to these Terms of Service. If you do not agree, please do not use the App.",
    ],
  ),
  _Section(
    "What the App Provides",
    paragraphs: [
      "The App offers AI prompts for image generation, prompt videos and VN video-editing templates that you can copy, use and download for your own creative work. Some content is free and some is premium.",
    ],
  ),
  _Section(
    "Your Account",
    bullets: [
      "You may use the App as a guest or sign in with Google.",
      "You are responsible for activity on your account and for keeping your device secure.",
      "You must give accurate information and must not misuse gift codes, referrals or premium features.",
    ],
  ),
  _Section(
    "Acceptable Use",
    paragraphs: ["You agree not to:"],
    bullets: [
      "Use the App or its prompts to create illegal, hateful, abusive, sexually explicit or misleading content, or content that harms others.",
      "Create content that impersonates real people in a deceptive or harmful way.",
      "Copy, scrape, resell or redistribute the App's content in bulk, or reverse-engineer the App.",
      "Interfere with the App's security, servers or ad systems — including clicking ads artificially or encouraging others to do so.",
      "Abuse gift codes, referrals or any reward system.",
    ],
  ),
  _Section(
    "Content and Intellectual Property",
    paragraphs: [
      "The App, its design, logo, text, prompts, videos and templates belong to PromptVerse or its licensors and are protected by law. You receive a personal, non-exclusive, non-transferable licence to use the content for your own creative projects.",
      "Images and videos you generate with third-party AI tools (such as Gemini or ChatGPT) are governed by those tools' own terms. You are responsible for how you use what you create.",
      "VN is a third-party video-editing app; we are not affiliated with it. Templates and QR codes are provided for convenience.",
    ],
  ),
  _Section(
    "Advertisements",
    paragraphs: [
      "The App is supported by advertisements from third parties such as Google AdMob. We are not responsible for the content of third-party ads or for any products or services they promote. Full-screen ads can be skipped or closed when the close option appears.",
    ],
  ),
  _Section(
    "Premium Access and Gift Codes",
    paragraphs: [
      "Premium access may be unlocked with a valid gift code or through our referral rewards. Gift codes have no cash value, cannot be sold or transferred for money, and may expire or be withdrawn if misused.",
    ],
  ),
  _Section(
    "Third-Party Services",
    paragraphs: [
      "The App opens or relies on third-party services such as Gemini, ChatGPT, Google, Firebase and AdMob. Your use of those services is subject to their own terms and policies.",
    ],
  ),
  _Section(
    "Disclaimer of Warranties",
    paragraphs: [
      "The App and its content are provided \"as is\" and \"as available\" without warranties of any kind. We do not guarantee that a prompt will give a particular result, or that the App will be uninterrupted or error-free.",
    ],
  ),
  _Section(
    "Limitation of Liability",
    paragraphs: [
      "To the fullest extent permitted by law, PromptVerse is not liable for any indirect, incidental or consequential damages arising from your use of the App or from content you create using it.",
    ],
  ),
  _Section(
    "Suspension and Termination",
    paragraphs: [
      "We may suspend or end your access to the App at any time if you break these Terms or misuse the App. You can stop using the App at any time.",
    ],
  ),
  _Section(
    "Changes to These Terms",
    paragraphs: [
      "We may update these Terms from time to time. Continued use of the App after changes means you accept the updated Terms.",
    ],
  ),
  _Section(
    "Governing Law",
    paragraphs: [
      "These Terms are governed by the laws of India.",
    ],
  ),
  _Section(
    "Contact Us",
    paragraphs: [
      "Questions about these Terms? Email us at $_supportEmail.",
    ],
  ),
];

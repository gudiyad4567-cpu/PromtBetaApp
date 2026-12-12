import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// A single, unified "How to Use" guide screen.
/// Covers: opening the app, copying a prompt, and opening a prompt
/// directly — all in one place (no separate sub-screens).
class HowToUseScreen extends StatelessWidget {
  const HowToUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final cardBg = isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade100;

    return Scaffold(
      appBar: AppBar(
        title: const Text("How to Use"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "A quick guide to getting the most out of PromptVerse.",
                style: TextStyle(fontSize: 13.5, color: subTextColor),
              ),
              const SizedBox(height: 18),

              _StepSection(
                cardBg: cardBg,
                textColor: textColor,
                icon: Icons.home_outlined,
                iconBg: AppColors.primary,
                stepNumber: "1",
                title: "Opening the App",
                points: const [
                  "Launch PromptVerse from your home screen — you'll land on the Home tab, showing trending and featured prompts.",
                  "Use the bottom navigation bar to switch between Home, Prompts, Help, and Profile.",
                  "Browse categories on the Prompts tab to find prompts by theme, style, or use case.",
                ],
              ),
              const SizedBox(height: 16),

              _StepSection(
                cardBg: cardBg,
                textColor: textColor,
                icon: Icons.copy_all_outlined,
                iconBg: AppColors.accent,
                stepNumber: "2",
                title: "Copying a Prompt",
                points: const [
                  "Tap on any prompt card to open its full details.",
                  "Tap the Copy button — the full prompt text is instantly copied to your clipboard.",
                  "Paste it directly into Gemini, ChatGPT, or any AI tool you use.",
                ],
              ),
              const SizedBox(height: 16),

              _StepSection(
                cardBg: cardBg,
                textColor: textColor,
                icon: Icons.open_in_new_rounded,
                iconBg: AppColors.primaryDark,
                stepNumber: "3",
                title: "Opening a Prompt Directly",
                points: const [
                  "Some prompts support a Direct Open action — this launches the prompt straight into the connected AI app.",
                  "Look for the Open in App icon next to a prompt's Copy button.",
                  "If the AI app isn't installed, you'll be guided to install it first.",
                ],
              ),

              const SizedBox(height: 20),
              Text(
                "Still have questions? Reach out from Help & Support on the app.",
                style: TextStyle(fontSize: 12.5, color: subTextColor),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepSection extends StatelessWidget {
  final Color cardBg;
  final Color textColor;
  final IconData icon;
  final Color iconBg;
  final String stepNumber;
  final String title;
  final List<String> points;

  const _StepSection({
    required this.cardBg,
    required this.textColor,
    required this.icon,
    required this.iconBg,
    required this.stepNumber,
    required this.title,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBg.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconBg, size: 20),
              ),
              const SizedBox(width: 10),
              Text(
                "Step $stepNumber",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: iconBg,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...points.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Icon(Icons.check_circle, size: 14, color: iconBg),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p,
                      style: TextStyle(fontSize: 13.5, height: 1.4, color: textColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
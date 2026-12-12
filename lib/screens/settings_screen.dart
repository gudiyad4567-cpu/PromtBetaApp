import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/auth_service.dart';
import '../services/theme_controller.dart';
import '../theme/app_colors.dart';
import 'splash_screen.dart';
import 'legal_screen.dart';

// FIX (Problem 1 — grey/blank Settings screen):
// The most likely cause is that wherever this screen is opened (e.g. a bottom
// nav bar / drawer), the code does something like:
//   SettingsScreen(user: FirebaseAuth.instance.currentUser!)
// If currentUser is momentarily null (guest sign-in still completing when the
// tap happens), that "!" throws and the whole route fails to build — in
// release mode Flutter shows a blank/grey screen instead of a visible error.
//
// This version keeps `user` OPTIONAL and falls back to
// FirebaseAuth.instance.currentUser itself, plus shows a safe loading state
// instead of crashing if no user is available yet at all. (Confirmed
// compatible with the current call site: SettingsScreen(user: widget.user).)
class SettingsScreen extends StatelessWidget {
  final User? user;

  const SettingsScreen({super.key, this.user});

  Future<void> _logout(BuildContext context) async {
    await AuthService().signOut();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const SplashScreen()),
        (route) => false,
      );
    }
  }

  void _showMsg(BuildContext context, String msg) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    }
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showMsg(context, "Could not open link");
    }
  }

  // NEW: Edit display name.
  Future<void> _editDisplayName(BuildContext context, User resolvedUser) async {
    final controller = TextEditingController(text: resolvedUser.displayName ?? "");
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Edit Name"),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Enter your name",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (newName == null || newName.isEmpty) return;
    try {
      await resolvedUser.updateDisplayName(newName);
      await resolvedUser.reload();
      _showMsg(context, "Name updated");
    } catch (e) {
      _showMsg(context, "Could not update name. Try again.");
    }
  }

  // NEW: Change password (only relevant for email/password accounts).
  Future<void> _changePassword(BuildContext context, User resolvedUser) async {
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Change Password"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: newPassController,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: "New password",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmPassController,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: "Confirm new password",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                if (newPassController.text.trim().length < 6) {
                  Navigator.pop(dialogContext, "short");
                  return;
                }
                if (newPassController.text.trim() != confirmPassController.text.trim()) {
                  Navigator.pop(dialogContext, "mismatch");
                  return;
                }
                Navigator.pop(dialogContext, newPassController.text.trim());
              },
              child: const Text("Update", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    final newPassword = newPassController.text.trim();
    newPassController.dispose();
    confirmPassController.dispose();

    if (result == null) return;
    if (result == "short") {
      _showMsg(context, "Password must be at least 6 characters");
      return;
    }
    if (result == "mismatch") {
      _showMsg(context, "Passwords do not match");
      return;
    }

    try {
      await resolvedUser.updatePassword(newPassword);
      _showMsg(context, "Password updated successfully");
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showMsg(context, "Please log out and log back in, then try again.");
      } else {
        _showMsg(context, e.message ?? "Could not update password.");
      }
    } catch (e) {
      _showMsg(context, "Could not update password. Try again.");
    }
  }

  // NEW: Clear cached images to free up memory / storage.
  Future<void> _clearCache(BuildContext context) async {
    imageCache.clear();
    imageCache.clearLiveImages();
    _showMsg(context, "Cache cleared");
  }

  // NEW: Delete account, with confirmation.
  Future<void> _deleteAccount(BuildContext context, User resolvedUser) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Delete Account?"),
          content: const Text(
            "This will permanently delete your account and all associated data. This action cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text("Delete", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await resolvedUser.delete();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const SplashScreen()),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showMsg(context, "Please log out and log back in, then try deleting again.");
      } else {
        _showMsg(context, e.message ?? "Could not delete account.");
      }
    } catch (e) {
      _showMsg(context, "Could not delete account. Try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUser = user ?? FirebaseAuth.instance.currentUser;

    // Guard: if there is genuinely no user yet (auth still initializing),
    // show a small loading state instead of a hard crash / blank screen.
    if (resolvedUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Settings", style: TextStyle(fontWeight: FontWeight.w800)),
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final screenBg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final email = resolvedUser.email ?? "";
    final name = resolvedUser.displayName ?? "Guest User";
    final firstLetter =
        email.isNotEmpty ? email[0].toUpperCase() : (name.isNotEmpty ? name[0].toUpperCase() : "G");

    final bool hasPasswordProvider = resolvedUser.providerData
        .any((p) => p.providerId == 'password');

    return Scaffold(
      backgroundColor: screenBg,
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- Account card ----
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [AppColors.primary, AppColors.primaryDark],
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 32,
                            backgroundColor: cardBg,
                            backgroundImage: resolvedUser.photoURL != null &&
                                    resolvedUser.photoURL!.isNotEmpty
                                ? NetworkImage(resolvedUser.photoURL!)
                                : null,
                            child: resolvedUser.photoURL == null || resolvedUser.photoURL!.isEmpty
                                ? Text(
                                    firstLetter,
                                    style: TextStyle(
                                      fontSize: 25,
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (email.isNotEmpty)
                                Text(
                                  email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: subTextColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _editDisplayName(context, resolvedUser),
                          icon: Icon(Icons.edit_outlined, color: AppColors.primary),
                          tooltip: "Edit name",
                        ),
                      ],
                    ),
                    if (hasPasswordProvider) ...[
                      const SizedBox(height: 8),
                      Divider(color: isDark ? Colors.white12 : Colors.grey.shade200),
                      const SizedBox(height: 4),
                      _SettingsTile(
                        icon: Icons.lock_outline_rounded,
                        iconColor: AppColors.primary,
                        title: "Change Password",
                        subtitle: "Update your account password",
                        textColor: textColor,
                        subTextColor: subTextColor,
                        onTap: () => _changePassword(context, resolvedUser),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ---- App theme card ----
              ValueListenableBuilder<ThemeMode>(
                valueListenable: ThemeController.themeMode,
                builder: (context, mode, _) {
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.palette_outlined, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Text(
                              "App Theme",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _ThemeOption(
                                label: "Light",
                                icon: Icons.light_mode_outlined,
                                selected: mode == ThemeMode.light,
                                onTap: () => ThemeController.setTheme(ThemeMode.light),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ThemeOption(
                                label: "Dark",
                                icon: Icons.dark_mode_outlined,
                                selected: mode == ThemeMode.dark,
                                onTap: () => ThemeController.setTheme(ThemeMode.dark),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ThemeOption(
                                label: "System",
                                icon: Icons.settings_suggest_outlined,
                                selected: mode == ThemeMode.system,
                                onTap: () => ThemeController.setTheme(ThemeMode.system),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // ---- Storage & Data ----
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: _SettingsTile(
                  icon: Icons.cleaning_services_outlined,
                  iconColor: AppColors.accent,
                  title: "Clear Cache",
                  subtitle: "Free up space by clearing cached images",
                  textColor: textColor,
                  subTextColor: subTextColor,
                  onTap: () => _clearCache(context),
                ),
              ),

              const SizedBox(height: 20),

              // ---- Legal ----
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _SettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      iconColor: AppColors.primary,
                      title: "Privacy Policy",
                      subtitle: null,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LegalScreen(doc: LegalDoc.privacy),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: isDark ? Colors.white12 : Colors.grey.shade200),
                    _SettingsTile(
                      icon: Icons.description_outlined,
                      iconColor: AppColors.primary,
                      title: "Terms of Service",
                      subtitle: null,
                      textColor: textColor,
                      subTextColor: subTextColor,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LegalScreen(doc: LegalDoc.terms),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  side: const BorderSide(color: AppColors.dangerRed),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(
                  Icons.logout,
                  color: AppColors.dangerRed,
                ),
                label: const Text(
                  "Log Out",
                  style: TextStyle(
                    color: AppColors.dangerRed,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () => _logout(context),
              ),

              const SizedBox(height: 14),

              TextButton.icon(
                onPressed: () => _deleteAccount(context, resolvedUser),
                icon: Icon(Icons.delete_outline, color: subTextColor, size: 18),
                label: Text(
                  "Delete Account",
                  style: TextStyle(color: subTextColor, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Color textColor;
  final Color subTextColor;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.textColor,
    required this.subTextColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: TextStyle(fontSize: 12, color: subTextColor))
          : null,
      trailing: Icon(Icons.arrow_forward_ios, size: 14, color: subTextColor),
      onTap: onTap,
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : (isDark ? const Color(0xFF2A2A2A) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : (isDark ? Colors.white12 : Colors.grey.shade300),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24,
              color: selected
                  ? Colors.white
                  : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.grey.shade400 : Colors.grey.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
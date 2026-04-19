import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const _kBg       = Color(0xFF0F0F0F);
const _kCard     = Color(0xFF1A1A1A);
const _kSurface  = Color(0xFF242424);
const _kPurple   = Color(0xFF7C4DFF);
const _kText     = Color(0xFFEEEEEE);
const _kSubText  = Color(0xFF888888);

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(color: _kText, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: _kBg,
        foregroundColor: _kText,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white.withOpacity(0.08)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        children: [

          // ── Account Section ──────────────────────────────────────
          _buildSectionLabel("Account"),
          const SizedBox(height: 10),
          _buildSettingsTile(
            context,
            icon: Icons.lock_outline,
            iconColor: const Color(0xFF7C4DFF),
            title: "Change Password",
            subtitle: "Update your account password",
            onTap: () => _showChangePasswordSheet(context),
          ),
          const SizedBox(height: 8),
          _buildSettingsTile(
            context,
            icon: Icons.delete_outline,
            iconColor: Colors.redAccent,
            title: "Delete Account",
            subtitle: "Permanently remove your account",
            onTap: () => _showDeleteAccountDialog(context),
            titleColor: Colors.redAccent,
          ),

          const SizedBox(height: 24),

          // ── Privacy Section ──────────────────────────────────────
          _buildSectionLabel("Privacy"),
          const SizedBox(height: 10),
          _buildSettingsTile(
            context,
            icon: Icons.privacy_tip_outlined,
            iconColor: const Color(0xFF1E88E5),
            title: "Privacy Settings",
            subtitle: "Control who can see your profile",
            onTap: () => _showPrivacySheet(context),
          ),

          const SizedBox(height: 24),

          // ── Notifications Section ─────────────────────────────────
          _buildSectionLabel("Notifications"),
          const SizedBox(height: 10),
          _buildNotificationTile(
            context,
            title: "Push Notifications",
            subtitle: "Receive app notifications",
            prefKey: "push_notifications",
          ),
          const SizedBox(height: 8),
          _buildNotificationTile(
            context,
            title: "Connection Requests",
            subtitle: "Notify when someone connects",
            prefKey: "connection_notifications",
          ),
          const SizedBox(height: 8),
          _buildNotificationTile(
            context,
            title: "Post Likes & Comments",
            subtitle: "Notify on post interactions",
            prefKey: "post_notifications",
          ),

          const SizedBox(height: 24),

          // ── About Section ─────────────────────────────────────────
          _buildSectionLabel("About"),
          const SizedBox(height: 10),
          _buildSettingsTile(
            context,
            icon: Icons.info_outline,
            iconColor: const Color(0xFF43A047),
            title: "About App",
            subtitle: "Version, licenses & more",
            onTap: () => _showAboutSheet(context),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ── Section Label ──────────────────────────────────────────────────────────
  Widget _buildSectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: _kSubText,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    );
  }

  // ── Settings Tile ──────────────────────────────────────────────────────────
  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          splashColor: _kPurple.withOpacity(0.1),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                            color: titleColor ?? _kText,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          )),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: const TextStyle(color: _kSubText, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Notification Toggle Tile ───────────────────────────────────────────────
  Widget _buildNotificationTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String prefKey,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isEnabled = true;
        return Container(
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.notifications_outlined,
                      color: Color(0xFFFF9800), size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: _kText,
                              fontWeight: FontWeight.w600,
                              fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: const TextStyle(color: _kSubText, fontSize: 12)),
                    ],
                  ),
                ),
                Switch(
                  value: isEnabled,
                  onChanged: (val) => setState(() => isEnabled = val),
                  activeColor: _kPurple,
                  activeTrackColor: _kPurple.withOpacity(0.3),
                  inactiveThumbColor: Colors.white38,
                  inactiveTrackColor: Colors.white12,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Change Password Sheet ──────────────────────────────────────────────────
  void _showChangePasswordSheet(BuildContext context) {
    final currentPassController = TextEditingController();
    final newPassController     = TextEditingController();
    final confirmPassController = TextEditingController();
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text("Change Password",
                  style: TextStyle(color: _kText, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _buildPasswordField("Current Password", currentPassController),
              const SizedBox(height: 12),
              _buildPasswordField("New Password", newPassController),
              const SizedBox(height: 12),
              _buildPasswordField("Confirm New Password", confirmPassController),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (newPassController.text != confirmPassController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Passwords do not match!"), backgroundColor: Colors.red),
                            );
                            return;
                          }
                          if (newPassController.text.length < 6) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Password must be at least 6 characters!"), backgroundColor: Colors.red),
                            );
                            return;
                          }
                          setState(() => isLoading = true);
                          try {
                            final user = FirebaseAuth.instance.currentUser!;
                            final cred = EmailAuthProvider.credential(
                              email: user.email!,
                              password: currentPassController.text.trim(),
                            );
                            await user.reauthenticateWithCredential(cred);
                            await user.updatePassword(newPassController.text.trim());
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Password updated successfully!"), backgroundColor: Colors.green),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
                              );
                            }
                          } finally {
                            setState(() => isLoading = false);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPurple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      : const Text("Update Password",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      obscureText: true,
      style: const TextStyle(color: _kText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _kSubText),
        filled: true,
        fillColor: _kSurface,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _kPurple, width: 1.5),
        ),
        prefixIcon: const Icon(Icons.lock_outline, color: _kSubText, size: 20),
      ),
    );
  }

  // ── Privacy Sheet ──────────────────────────────────────────────────────────
  void _showPrivacySheet(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots(),
        builder: (context, snapshot) {
          bool isPrivate = false;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            isPrivate = data['isPrivate'] ?? false;
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                        color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text("Privacy Settings",
                    style: TextStyle(color: _kText, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: _kSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.07)),
                  ),
                  child: SwitchListTile(
                    title: const Text("Private Account",
                        style: TextStyle(color: _kText, fontWeight: FontWeight.w600)),
                    subtitle: const Text("Only connections can see your posts",
                        style: TextStyle(color: _kSubText, fontSize: 12)),
                    value: isPrivate,
                    activeColor: _kPurple,
                    activeTrackColor: _kPurple.withOpacity(0.3),
                    inactiveThumbColor: Colors.white38,
                    inactiveTrackColor: Colors.white12,
                    onChanged: (val) {
                      FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .update({'isPrivate': val});
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _kPurple.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _kPurple.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline, color: _kPurple, size: 18),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "When private, only your connections can see your profile and posts.",
                          style: TextStyle(color: _kSubText, fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── About Sheet ────────────────────────────────────────────────────────────
  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                color: _kPurple.withOpacity(0.15),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _kPurple.withOpacity(0.3)),
              ),
              child: const Icon(Icons.school_outlined, color: _kPurple, size: 36),
            ),
            const SizedBox(height: 14),
            const Text("Campus Hive",
                style: TextStyle(color: _kText, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text("Version 1.0.0",
                style: TextStyle(color: _kSubText, fontSize: 13)),
            const SizedBox(height: 6),
            const Text(
              "A smart campus community app connecting students, teachers, and campus life.",
              textAlign: TextAlign.center,
              style: TextStyle(color: _kSubText, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.white12),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.copyright, color: _kSubText, size: 14),
                SizedBox(width: 4),
                Text("2026 Campus Hive. All rights reserved.",
                    style: TextStyle(color: _kSubText, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Delete Account Dialog ──────────────────────────────────────────────────
  void _showDeleteAccountDialog(BuildContext context) {
    final passwordController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: _kCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Delete Account?",
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "This will permanently delete your account and all your data. This action cannot be undone.",
                style: TextStyle(color: _kSubText, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                style: const TextStyle(color: _kText),
                decoration: InputDecoration(
                  hintText: "Enter your password to confirm",
                  hintStyle: const TextStyle(color: _kSubText, fontSize: 13),
                  filled: true,
                  fillColor: _kSurface,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
                  ),
                  prefixIcon: const Icon(Icons.lock_outline, color: _kSubText, size: 18),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: _kSubText)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: isLoading
                  ? null
                  : () async {
                      setState(() => isLoading = true);
                      try {
                        final user = FirebaseAuth.instance.currentUser!;
                        final cred = EmailAuthProvider.credential(
                          email: user.email!,
                          password: passwordController.text.trim(),
                        );
                        await user.reauthenticateWithCredential(cred);
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .delete();
                        await user.delete();
                        if (context.mounted) Navigator.of(context).pop();
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
                          );
                        }
                      } finally {
                        setState(() => isLoading = false);
                      }
                    },
              child: isLoading
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text("Delete", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
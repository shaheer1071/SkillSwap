import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Admin ──────────────────────────────────────────────────────
          const _SectionLabel('ADMIN'),
          _SettingsGroup(isDark: isDark, tiles: [
            _SettingsTile(
              icon: Icons.admin_panel_settings_rounded,
              iconColor: const Color(0xFF4F46E5),
              title: 'Admin Panel',
              subtitle: 'Manage users, skills & sessions',
              onTap: () => context.push('/admin'),
              showDivider: false,
            ),
          ]),
          const SizedBox(height: 16),

          // ── Account ────────────────────────────────────────────────────
          const _SectionLabel('ACCOUNT'),
          _SettingsGroup(isDark: isDark, tiles: [
            _SettingsTile(
              icon: Icons.manage_accounts_outlined,
              iconColor: AppTheme.primary,
              title: 'Edit Profile',
              subtitle: 'Update name, bio, and skills',
              onTap: () => context.push('/edit-profile'),
            ),
            _SettingsTile(
              icon: Icons.bar_chart_rounded,
              iconColor: AppTheme.secondary,
              title: 'Progress & Badges',
              subtitle: 'View your learning journey',
              onTap: () => context.push('/progress'),
              showDivider: false,
            ),
          ]),
          const SizedBox(height: 16),

          // ── Preferences ────────────────────────────────────────────────
          const _SectionLabel('PREFERENCES'),
          _SettingsGroup(isDark: isDark, tiles: [
            const _ThemeTile(),
            _SettingsTile(
              icon: Icons.notifications_outlined,
              iconColor: AppTheme.success,
              title: 'Notifications',
              subtitle: 'Manage push notifications',
              trailing: Switch(
                value: true,
                onChanged: (_) {},
                activeThumbColor: Colors.white,
                activeTrackColor: AppTheme.primary,
              ),
              showDivider: false,
            ),
          ]),
          const SizedBox(height: 16),

          // ── Privacy ────────────────────────────────────────────────────
          const _SectionLabel('PRIVACY & SECURITY'),
          _SettingsGroup(isDark: isDark, tiles: [
            _SettingsTile(
              icon: Icons.privacy_tip_outlined,
              iconColor: AppTheme.error,
              title: 'Privacy Settings',
              subtitle: 'Control your data and visibility',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.lock_outline,
              iconColor: const Color(0xFF7C3AED),
              title: 'Change Password',
              subtitle: 'Update your account password',
              onTap: () {},
              showDivider: false,
            ),
          ]),
          const SizedBox(height: 16),

          // ── Support ────────────────────────────────────────────────────
          const _SectionLabel('SUPPORT'),
          _SettingsGroup(isDark: isDark, tiles: [
            _SettingsTile(
              icon: Icons.help_outline_rounded,
              iconColor: AppTheme.secondary,
              title: 'Help Center',
              subtitle: 'FAQs and contact support',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.info_outline_rounded,
              iconColor: AppTheme.textSecondary,
              title: 'About SkillSwap',
              subtitle: 'Version 1.0.0',
              onTap: () => _showAbout(context),
              showDivider: false,
            ),
          ]),
          const SizedBox(height: 28),

          // ── Delete Account ─────────────────────────────────────────────
          GestureDetector(
            onTap: () => _confirmDeleteAccount(context),
            child: Container(
              height: 52,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppTheme.error.withAlpha(8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.error.withAlpha(30)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_forever_rounded,
                      color: AppTheme.error, size: 18),
                  SizedBox(width: 8),
                  Text('Delete Account',
                      style: TextStyle(
                          color: AppTheme.error,
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                ],
              ),
            ),
          ),

          // ── Logout ─────────────────────────────────────────────────────
          GestureDetector(
            onTap: () => _confirmLogout(context),
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.error.withAlpha(12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.error.withAlpha(40)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded, color: AppTheme.error, size: 18),
                  SizedBox(width: 8),
                  Text('Log Out',
                      style: TextStyle(
                          color: AppTheme.error,
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'SkillSwap',
      applicationVersion: '1.0.0',
      applicationLegalese:
          '© 2024 SkillSwap — Peer-to-peer skill exchange for Pakistani students.',
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Account',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
            'This will permanently delete your account and all your data. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              minimumSize: const Size(100, 44),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              final uid =
                  context.read<AuthStateProvider>().user?.uid;
              if (uid == null) return;
              try {
                await FirestoreService().deleteUser(uid);
                await FirebaseAuth.instance.currentUser?.delete();
                if (context.mounted) {
                  context.read<UserProvider>().clear();
                  context.go('/login');
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Could not delete account: $e'),
                      backgroundColor: AppTheme.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    final auth = context.read<AuthStateProvider>();
    final userProvider = context.read<UserProvider>();

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log Out',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content:
            const Text('Are you sure you want to log out of your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              minimumSize: const Size(100, 44),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await auth.signOut();
              userProvider.clear();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

// ── Theme tile (needs watch) ───────────────────────────────────────────────────
class _ThemeTile extends StatelessWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return _SettingsTile(
      icon: theme.isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
      iconColor:
          theme.isDark ? const Color(0xFF818CF8) : const Color(0xFFF59E0B),
      title: 'Dark Mode',
      subtitle: theme.isDark ? 'Currently dark' : 'Currently light',
      trailing: Switch(
        value: theme.isDark,
        onChanged: (_) => theme.toggle(),
        activeThumbColor: Colors.white,
        activeTrackColor: AppTheme.primary,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: const Color(0xFFCBD5E1),
      ),
    );
  }
}

// ── Section label ──────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
      child: Text(text,
          style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
              letterSpacing: 1.2)),
    );
  }
}

// ── Group container ────────────────────────────────────────────────────────────
class _SettingsGroup extends StatelessWidget {
  final bool isDark;
  final List<Widget> tiles;
  const _SettingsGroup({required this.isDark, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppTheme.darkDivider : AppTheme.divider),
      ),
      child: Column(children: tiles),
    );
  }
}

// ── Individual tile ────────────────────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconColor.withAlpha(15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      Text(subtitle,
                          style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppTheme.darkTextSecondary
                                  : AppTheme.textSecondary)),
                    ],
                  ),
                ),
                trailing ??
                    (onTap != null
                        ? const Icon(Icons.chevron_right_rounded,
                            color: AppTheme.textSecondary, size: 20)
                        : const SizedBox.shrink()),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 62,
            color:
                isDark ? AppTheme.darkDivider : AppTheme.divider,
          ),
      ],
    );
  }
}

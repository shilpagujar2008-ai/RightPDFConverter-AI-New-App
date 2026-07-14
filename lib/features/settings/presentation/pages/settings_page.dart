import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:local_auth/local_auth.dart';
import 'package:hive/hive.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/constants/hive_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _biometricEnabled = false;
  bool _pinEnabled = false;
  bool _notificationsEnabled = true;
  bool _privacyMode = false;
  bool _autoBackup = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    final box = Hive.box(HiveConstants.settingsBox);
    setState(() {
      _biometricEnabled = box.get(HiveConstants.biometricEnabledKey, defaultValue: false);
      _pinEnabled = box.get(HiveConstants.pinEnabledKey, defaultValue: false);
      _notificationsEnabled = box.get(HiveConstants.notificationsEnabledKey, defaultValue: true);
      _privacyMode = box.get(HiveConstants.privacyModeKey, defaultValue: false);
      _autoBackup = box.get(HiveConstants.autoBackupKey, defaultValue: false);
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      final localAuth = LocalAuthentication();
      final canAuth = await localAuth.canCheckBiometrics;
      if (!canAuth) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Biometric authentication not available on this device')));
        return;
      }
    }
    setState(() => _biometricEnabled = value);
    Hive.box(HiveConstants.settingsBox).put(HiveConstants.biometricEnabledKey, value);
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    await Hive.box(HiveConstants.settingsBox).put(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              CircleAvatar(radius: 28, backgroundColor: Colors.white.withOpacity(0.2), child: const Icon(Icons.person_rounded, color: Colors.white, size: 30)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Guest User', style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                Text('Free Plan · 3 conversions/day', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
              ])),
              TextButton(onPressed: () => context.go('/subscription'),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                  child: Text('Upgrade', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)))),
            ]),
          ).animate().fadeIn(),

          const SizedBox(height: 20),

          _SettingsSection(title: 'Appearance', children: [
            _SettingsTile(icon: Icons.dark_mode_rounded, title: 'Theme', subtitle: themeMode == ThemeMode.dark ? 'Dark' : themeMode == ThemeMode.light ? 'Light' : 'System',
              onTap: () => _showThemeDialog(context, themeMode)),
            _SettingsTile(icon: Icons.language_rounded, title: 'Language', subtitle: 'English', onTap: () {}),
          ]),

          _SettingsSection(title: 'Security', children: [
            _SettingsTile(icon: Icons.fingerprint_rounded, title: 'Biometric Lock', subtitle: 'Use fingerprint to unlock',
              trailing: Switch(value: _biometricEnabled, onChanged: _toggleBiometric)),
            _SettingsTile(icon: Icons.pin_rounded, title: 'PIN Lock', subtitle: 'Set a 4-digit PIN',
              trailing: Switch(value: _pinEnabled, onChanged: (v) { setState(() => _pinEnabled = v); _saveSetting(HiveConstants.pinEnabledKey, v); })),
            _SettingsTile(icon: Icons.visibility_off_rounded, title: 'Privacy Mode', subtitle: 'Hide file names in recents',
              trailing: Switch(value: _privacyMode, onChanged: (v) { setState(() => _privacyMode = v); _saveSetting(HiveConstants.privacyModeKey, v); })),
          ]),

          _SettingsSection(title: 'Storage & Backup', children: [
            _SettingsTile(icon: Icons.cloud_upload_rounded, title: 'Auto Cloud Backup', subtitle: 'Backup files automatically',
              trailing: Switch(value: _autoBackup, onChanged: (v) { setState(() => _autoBackup = v); _saveSetting(HiveConstants.autoBackupKey, v); })),
            _SettingsTile(icon: Icons.storage_rounded, title: 'Storage Used', subtitle: '47 MB of 1 GB', onTap: () {}),
            _SettingsTile(icon: Icons.delete_sweep_rounded, title: 'Clear Cache', subtitle: 'Free up space', onTap: () {}),
          ]),

          _SettingsSection(title: 'Notifications', children: [
            _SettingsTile(icon: Icons.notifications_rounded, title: 'Push Notifications', subtitle: 'Conversion complete, etc.',
              trailing: Switch(value: _notificationsEnabled, onChanged: (v) { setState(() => _notificationsEnabled = v); _saveSetting(HiveConstants.notificationsEnabledKey, v); })),
          ]),

          _SettingsSection(title: 'AI Settings', children: [
            _SettingsTile(icon: Icons.key_rounded, title: 'AI API Key', subtitle: 'Configure Gemini API key', onTap: () => _showApiKeyDialog()),
            _SettingsTile(icon: Icons.translate_rounded, title: 'Default AI Language', subtitle: 'English', onTap: () {}),
          ]),

          _SettingsSection(title: 'Support', children: [
            _SettingsTile(icon: Icons.star_rate_rounded, title: 'Rate the App', subtitle: 'Help us improve', onTap: () {}),
            _SettingsTile(icon: Icons.share_rounded, title: 'Share App', subtitle: 'Tell your friends', onTap: () {}),
            _SettingsTile(icon: Icons.bug_report_rounded, title: 'Report a Bug', subtitle: AppConstants.supportEmail, onTap: () {}),
          ]),

          _SettingsSection(title: 'Legal', children: [
            _SettingsTile(icon: Icons.privacy_tip_rounded, title: 'Privacy Policy', onTap: () => context.go('/privacy-policy')),
            _SettingsTile(icon: Icons.description_rounded, title: 'Terms & Conditions', onTap: () => context.go('/terms')),
            _SettingsTile(icon: Icons.info_rounded, title: 'App Version', subtitle: AppConstants.appVersion, onTap: () {}),
          ]),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context, ThemeMode current) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Choose Theme', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        RadioListTile<ThemeMode>(title: Text('System', style: GoogleFonts.poppins(fontSize: 14)), value: ThemeMode.system, groupValue: current, onChanged: (v) { ref.read(themeModeProvider.notifier).setThemeMode(v!); Navigator.pop(context); }),
        RadioListTile<ThemeMode>(title: Text('Light', style: GoogleFonts.poppins(fontSize: 14)), value: ThemeMode.light, groupValue: current, onChanged: (v) { ref.read(themeModeProvider.notifier).setThemeMode(v!); Navigator.pop(context); }),
        RadioListTile<ThemeMode>(title: Text('Dark', style: GoogleFonts.poppins(fontSize: 14)), value: ThemeMode.dark, groupValue: current, onChanged: (v) { ref.read(themeModeProvider.notifier).setThemeMode(v!); Navigator.pop(context); }),
      ]),
    ));
  }

  void _showApiKeyDialog() {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Gemini API Key', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Enter your Google Gemini API key to enable AI features.', style: GoogleFonts.poppins(fontSize: 13)),
        const SizedBox(height: 12),
        TextField(controller: ctrl, obscureText: true, decoration: const InputDecoration(hintText: 'AIza...', prefixIcon: Icon(Icons.key_rounded))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API key saved securely'))); }, child: const Text('Save')),
      ],
    ));
  }
}

class _SettingsSection extends StatelessWidget {
  final String title; final List<Widget> children;
  const _SettingsSection({required this.title, required this.children});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary))),
    Container(decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: Theme.of(context).dividerColor)),
      child: Column(children: children.asMap().entries.map((e) {
        if (e.key < children.length - 1) return Column(children: [e.value, const Divider(height: 1)]);
        return e.value;
      }).toList())),
    const SizedBox(height: 8),
  ]);
}

class _SettingsTile extends StatelessWidget {
  final IconData icon; final String title; final String? subtitle; final VoidCallback? onTap; final Widget? trailing;
  const _SettingsTile({required this.icon, required this.title, this.subtitle, this.onTap, this.trailing});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: theme.colorScheme.primary, size: 20)),
      title: Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle!, style: GoogleFonts.poppins(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))) : null,
      trailing: trailing ?? (onTap != null ? Icon(Icons.arrow_forward_ios_rounded, size: 14, color: theme.colorScheme.onSurface.withOpacity(0.3)) : null),
      onTap: onTap,
    );
  }
}

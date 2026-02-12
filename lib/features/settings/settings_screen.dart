import 'package:flutter/material.dart';
import '../../common/theme/nish_tokens.dart';
import '../../common/utils/data_utility.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isSeeding = false;
  bool _isResetting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NishTokens.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(title: 'Data Management'),

          _SettingsTile(
            icon: Icons.auto_awesome,
            title: 'Seed Demo Data',
            subtitle: 'Add sample entries for testing (saves to DB)',
            trailing: _isSeeding
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Switch(
                    value: false,
                    onChanged: (v) async {
                      if (v) {
                        await DataUtility.seedDemoData();
                        if (!context.mounted) return;
                        setState(() => _isSeeding = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Demo data seeded!')),
                        );
                      }
                    },
                  ),
          ),

          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.delete_sweep_outlined,
            title: 'Reset Today Only',
            subtitle: 'Wipe all logs for today only',
            textColor: NishTokens.expense,
            trailing: _isResetting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: NishTokens.expense,
                    ),
                  )
                : null,
            onTap: _isResetting ? null : () => _confirmResetToday(context),
          ),

          _SettingsTile(
            icon: Icons.dangerous_outlined,
            title: 'Wipe ALL Data',
            subtitle: 'Delete everything and restart onboarding',
            textColor: NishTokens.expense,
            onTap: () => _confirmResetAll(context),
          ),

          const Divider(height: 32),
          _SectionHeader(title: 'Import / Export'),

          _SettingsTile(
            icon: Icons.upload_file_outlined,
            title: 'Export JSON',
            subtitle: 'Feature coming soon',
            onTap: null,
          ),

          _SettingsTile(
            icon: Icons.download_for_offline_outlined,
            title: 'Import JSON',
            subtitle: 'Feature coming soon',
            onTap: null,
          ),

          const Divider(height: 32),
          _SectionHeader(title: 'System'),

          _SettingsTile(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: '1.0.0 (Stabilization Phase)',
          ),
        ],
      ),
    );
  }

  Future<void> _confirmResetToday(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NishTokens.surface,
        title: const Text(
          'Confirm Reset',
          style: TextStyle(color: NishTokens.expense),
        ),
        content: const Text(
          'This will permanently delete all records for today. Continue?',
          style: TextStyle(color: NishTokens.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'RESET',
              style: TextStyle(color: NishTokens.expense),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isResetting = true);
      await DataUtility.resetTodayOnly();
      if (!context.mounted) return;
      setState(() => _isResetting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Today\'s data has been reset.')),
      );
    }
  }

  Future<void> _confirmResetAll(BuildContext context) async {
    final TextEditingController confirmCtrl = TextEditingController();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NishTokens.surface,
        title: const Text(
          'WIPE ALL DATA',
          style: TextStyle(color: NishTokens.expense),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This will factory reset the app. All your data will be GONE. Type "DELETE" below to confirm.',
              style: TextStyle(color: NishTokens.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmCtrl,
              decoration: const InputDecoration(
                hintText: 'DELETE',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(color: NishTokens.textPrimary),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: NishTokens.expense,
            ),
            onPressed: () {
              if (confirmCtrl.text == 'DELETE') {
                Navigator.pop(context, true);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Incorrect text.')),
                );
              }
            },
            child: const Text(
              'ERASE EVERYTHING',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DataUtility.resetAllData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All data wiped. Restarting app...')),
      );
      // Onboarding check in AppShell will catch isSetupComplete = false
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: NishTokens.primary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? textColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: NishTokens.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: textColor ?? NishTokens.textSecondary),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? NishTokens.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: NishTokens.textMuted, fontSize: 12),
        ),
        trailing: trailing,
      ),
    );
  }
}

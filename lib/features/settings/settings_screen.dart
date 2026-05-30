import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/providers/settings_provider.dart';
import 'package:vaultflow/core/services/export_service.dart';
import 'package:vaultflow/core/database/isar_database.dart';
import 'package:vaultflow/core/services/developer_log_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _importController = TextEditingController();

  @override
  void dispose() {
    _importController.dispose();
    super.dispose();
  }

  void _triggerRestoreDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.elevatedCardBg,
        title: const Text('Restore Backup', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Paste your VaultFlow JSON backup string below to restore all transactions, budgets, subscriptions, and profile preferences.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: TextField(
                controller: _importController,
                maxLines: 5,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 11, fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  hintText: 'Paste backup JSON here...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCyan),
            onPressed: () async {
              final jsonText = _importController.text.trim();
              if (jsonText.isEmpty) return;

              final success = await ref.read(exportServiceProvider).restoreAllData(jsonText);
              if (mounted) {
                Navigator.pop(context);
                _importController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppTheme.elevatedCardBg,
                    content: Text(
                      success
                          ? 'All ledger data restored successfully!'
                          : 'Failed to restore: invalid backup string.',
                      style: TextStyle(color: success ? AppTheme.income : AppTheme.expense),
                    ),
                  ),
                );
              }
            },
            child: const Text('Restore', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _triggerResetConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.elevatedCardBg,
        title: const Text('Clear Database?', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: const Text(
          'This action will permanently delete all records (transactions, budgets, savings, subscriptions) from your secure vault. This cannot be undone!',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.expense),
            onPressed: () async {
              await IsarDatabase.instance.clearAll();
              ref.invalidate(settingsNotifierProvider);
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppTheme.elevatedCardBg,
                    content: Text('All local database records cleared.', style: TextStyle(color: AppTheme.expense)),
                  ),
                );
              }
            },
            child: const Text('Clear All', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsNotifierProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings & Security',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          // Background atmospheric purple glow
          Positioned(
            top: -size.height * 0.15,
            left: -size.width * 0.2,
            child: Container(
              width: size.width * 0.9,
              height: size.width * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accent.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          settingsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.accentCyan)),
            error: (err, st) => Center(child: Text('Error: $err', style: const TextStyle(color: AppTheme.expense))),
            data: (settings) {
              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                children: [
                  // Section: Security & Privacy
                  _buildSectionHeader('SECURITY & PRIVACY'),
                  GlassCard(
                    child: Column(
                      children: [
                        _buildSwitchTile(
                          icon: Icons.fingerprint,
                          title: 'Biometric Pin Lock',
                          subtitle: 'Require biometric scan to unlock vault',
                          value: settings.biometricLock,
                          onChanged: (val) {
                            HapticFeedback.lightImpact();
                            ref.read(settingsNotifierProvider.notifier).toggleBiometricLock(val);
                          },
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildSwitchTile(
                          icon: Icons.face_unlock_rounded,
                          title: 'Face ID Verification',
                          subtitle: 'Use face scan when biometric triggers',
                          value: settings.faceIdEnabled,
                          onChanged: (val) {
                            HapticFeedback.lightImpact();
                            ref.read(settingsNotifierProvider.notifier).toggleFaceId(val);
                          },
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildSwitchTile(
                          icon: Icons.visibility_off_outlined,
                          title: 'Mask Balances',
                          subtitle: 'Obscure cash sums on dashboard screen',
                          value: settings.hideBalances,
                          onChanged: (val) {
                            HapticFeedback.lightImpact();
                            ref.read(settingsNotifierProvider.notifier).toggleHideBalances(val);
                          },
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildActionTile(
                          icon: Icons.privacy_tip_outlined,
                          title: 'Privacy Policy Ledger',
                          subtitle: 'View local data security commitments',
                          onTap: _showPrivacyPolicyBottomSheet,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Section: Notification Settings
                  _buildSectionHeader('PUSH NOTIFICATIONS'),
                  GlassCard(
                    child: Column(
                      children: [
                        _buildSwitchTile(
                          icon: Icons.trending_up,
                          title: 'Budget Alert Limits',
                          subtitle: 'Warn when budget is near capacity (85%+)',
                          value: settings.budgetAlerts,
                          onChanged: (val) {
                            ref.read(settingsNotifierProvider.notifier).setNotificationPreferences(budgetAlerts: val);
                          },
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildSwitchTile(
                          icon: Icons.movie_outlined,
                          title: 'Subscription Reminders',
                          subtitle: 'Alert 3 days prior to renewal dates',
                          value: settings.subscriptionReminders,
                          onChanged: (val) {
                            ref.read(settingsNotifierProvider.notifier).setNotificationPreferences(subscriptionReminders: val);
                          },
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildSwitchTile(
                          icon: Icons.emoji_events_outlined,
                          title: 'Savings Milestones',
                          subtitle: 'Notify at 25%, 50%, 75% target stages',
                          value: settings.savingsMilestones,
                          onChanged: (val) {
                            ref.read(settingsNotifierProvider.notifier).setNotificationPreferences(savingsMilestones: val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Section: Backup & Export
                  _buildSectionHeader('BACKUP & DATA MANAGEMENT'),
                  GlassCard(
                    child: Column(
                      children: [
                        _buildActionTile(
                          icon: Icons.file_download_outlined,
                          title: 'Export Transactions Ledger (CSV)',
                          subtitle: 'Generate sharing file with clean CSV layout',
                          onTap: () async {
                            HapticFeedback.mediumImpact();
                            try {
                              await ref.read(exportServiceProvider).exportTransactionsToCsv();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: AppTheme.income,
                                    content: Text('Transactions ledger successfully compiled & shared.'),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppTheme.expense,
                                    content: Text('Export anomaly detected: ${e.toString().replaceAll('Exception: ', '')}'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildActionTile(
                          icon: Icons.cloud_download_outlined,
                          title: 'Create Vault Backup (JSON)',
                          subtitle: 'Download complete state configuration',
                          onTap: () async {
                            HapticFeedback.mediumImpact();
                            try {
                              await ref.read(exportServiceProvider).backupAllData();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    backgroundColor: AppTheme.income,
                                    content: Text('Secure JSON ledger backup generated & shared.'),
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppTheme.expense,
                                    content: Text('Backup anomaly detected: ${e.toString().replaceAll('Exception: ', '')}'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildActionTile(
                          icon: Icons.cloud_upload_outlined,
                          title: 'Restore Database Backup',
                          subtitle: 'Paste JSON backup data code directly',
                          onTap: _triggerRestoreDialog,
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildActionTile(
                          icon: Icons.delete_forever_outlined,
                          title: 'Clear Database Ledger',
                          subtitle: 'Permanently wipe local Isar databases',
                          textColor: AppTheme.expense,
                          onTap: _triggerResetConfirmation,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Section: App Info
                  _buildSectionHeader('ABOUT VAULTFLOW'),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('VaultFlow Engine Version', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                            Text('v1.0.0+1 (Release-Candidate)',
                                style: TextStyle(color: AppTheme.accentCyan.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Cryptographic Protocol', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                            Text('AES-256 (On-Device)', style: TextStyle(color: AppTheme.textPrimary.withOpacity(0.7), fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        const Text(
                          'Track every rupee. Predict every move.\nDesigned for ultimate financial privacy. All tracking algorithms execute 100% on-device. VaultFlow gathers zero network data.',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, height: 1.5),
                        ),
                        const Divider(color: Colors.white10, height: 24),
                        _buildActionTile(
                          icon: Icons.developer_mode_outlined,
                          title: 'Developer Diagnostic Console',
                          subtitle: 'View real-time engine logs and diagnostics',
                          onTap: _showDeveloperDebugConsole,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 6.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.accentLight,
          fontSize: 10,
          letterSpacing: 2.0,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.elevatedCardBg,
              ),
              child: Icon(icon, color: AppTheme.accentCyan, size: 18),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
              ],
            ),
          ],
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.accentCyan,
          activeTrackColor: AppTheme.accentCyan.withOpacity(0.3),
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.elevatedCardBg,
                  ),
                  child: Icon(icon, color: textColor ?? AppTheme.textSecondary, size: 18),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: textColor ?? AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
              ],
            ),
            Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary.withOpacity(0.5), size: 12),
          ],
        ),
      ),
    );
  }

  void _showDeveloperDebugConsole() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Consumer(
          builder: (context, ref, child) {
            final allLogs = ref.watch(developerLogProvider);
            
            // Define active filter state inside modal
            final filterAreas = ['ALL', 'SYSTEM', 'DATABASE', 'SMS_PARSER', 'NOTIFICATIONS', 'OCR', 'ANALYTICS'];
            
            // Store active filter locally (will default to ALL if not specified)
            final activeFilter = ref.watch(_activeLogFilterProvider);
            
            final logs = activeFilter == 'ALL'
                ? allLogs
                : allLogs.where((l) => l.area == activeFilter).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: AppTheme.background.withOpacity(0.97),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(color: AppTheme.border),
                boxShadow: AppTheme.premiumGlow(AppTheme.accent, opacity: 0.15),
              ),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppTheme.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.accent.withOpacity(0.12),
                            ),
                            child: const Icon(Icons.developer_mode_outlined, color: AppTheme.accentLight, size: 24),
                          ),
                          const SizedBox(width: 14),
                          const Text(
                            'Diagnostic Console',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.copy_all_outlined, color: AppTheme.accentLight),
                            tooltip: 'Copy all to Clipboard',
                            onPressed: () async {
                              await ref.read(developerLogProvider.notifier).copyLogsToClipboard();
                              HapticFeedback.mediumImpact();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('All diagnostics copied to clipboard!'),
                                    backgroundColor: AppTheme.accent,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_sweep_outlined, color: AppTheme.expense),
                            tooltip: 'Clear telemetry buffer',
                            onPressed: () {
                              ref.read(developerLogProvider.notifier).clearLogs();
                              HapticFeedback.mediumImpact();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Horizontal filter ChoiceChips
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: filterAreas.length,
                      itemBuilder: (context, idx) {
                        final area = filterAreas[idx];
                        final isSelected = activeFilter == area;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(
                              area,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.black : AppTheme.textPrimary,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppTheme.accentCyan,
                            backgroundColor: AppTheme.cardBg,
                            onSelected: (_) {
                              ref.read(_activeLogFilterProvider.notifier).state = area;
                              HapticFeedback.lightImpact();
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 8),
                  
                  Expanded(
                    child: logs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.analytics_outlined, color: AppTheme.textSecondary.withOpacity(0.3), size: 48),
                                const SizedBox(height: 12),
                                Text(
                                  activeFilter == 'ALL' 
                                      ? 'No telemetry logs recorded yet.'
                                      : 'No logs for area $activeFilter yet.',
                                  style: const TextStyle(color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: logs.length,
                            itemBuilder: (context, index) {
                              final log = logs[index];
                              final Color areaColor = _getLogAreaColor(log.area);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppTheme.cardBg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: areaColor.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: areaColor.withOpacity(0.3)),
                                          ),
                                          child: Text(
                                            log.area,
                                            style: TextStyle(
                                              color: areaColor,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 9,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          log.formattedTime,
                                          style: TextStyle(
                                            color: AppTheme.textSecondary.withOpacity(0.6),
                                            fontSize: 10,
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      log.message,
                                      style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontSize: 12,
                                        height: 1.4,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getLogAreaColor(String area) {
    switch (area) {
      case 'DATABASE':
        return AppTheme.income;
      case 'SMS_PARSER':
        return AppTheme.accentCyan;
      case 'NOTIFICATIONS':
        return AppTheme.savings;
      case 'OCR':
        return AppTheme.accentLight;
      case 'ANALYTICS':
        return AppTheme.accent;
      default:
        return AppTheme.textSecondary;
    }
  }

  void _showPrivacyPolicyBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: AppTheme.background.withOpacity(0.96),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: AppTheme.border),
          boxShadow: AppTheme.premiumGlow(AppTheme.accent, opacity: 0.15),
        ),
        padding: const EdgeInsets.all(28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.accentCyan.withOpacity(0.12),
                  ),
                  child: const Icon(Icons.privacy_tip_outlined, color: AppTheme.accentCyan, size: 24),
                ),
                const SizedBox(width: 14),
                const Text(
                  'Privacy & Security Shield',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.white10),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  const Text(
                    'VaultFlow processes all financial data locally on your device.',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // "We do NOT" section with warning border
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.expense.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.expense.withOpacity(0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.gpp_bad_outlined, color: AppTheme.expense, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'WE DO NOT',
                              style: TextStyle(
                                color: AppTheme.expense,
                                fontSize: 11,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildBulletPoint(Icons.cloud_off, 'Upload bank data to external servers'),
                        _buildBulletPoint(Icons.storage_rounded, 'Store your SMS remotely'),
                        _buildBulletPoint(Icons.share_outlined, 'Share financial info with third parties'),
                        _buildBulletPoint(Icons.track_changes_outlined, 'Track personal transactions externally'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // "Permissions used only for" section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.accentCyan.withOpacity(0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.gpp_good_outlined, color: AppTheme.accentCyan, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'PERMISSIONS ARE USED ONLY FOR',
                              style: TextStyle(
                                color: AppTheme.accentCyan,
                                fontSize: 11,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildBulletPoint(Icons.check_circle_outline, 'Transaction detection via SMS / notifications'),
                        _buildBulletPoint(Icons.check_circle_outline, 'OCR bill scanning via local camera'),
                        _buildBulletPoint(Icons.check_circle_outline, 'Local finance analytics on-device'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Concluding statement
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.income.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.income.withOpacity(0.2)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.shield_outlined, color: AppTheme.income, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'All data remains on-device unless explicitly exported by the user.',
                            style: TextStyle(
                              color: AppTheme.income,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              height: 1.4,
                            ),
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
    );
  }

  Widget _buildBulletPoint(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondary.withOpacity(0.7)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final _activeLogFilterProvider = StateProvider.autoDispose<String>((ref) => 'ALL');

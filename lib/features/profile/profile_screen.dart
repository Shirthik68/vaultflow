import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/providers/settings_provider.dart';
import 'package:vaultflow/core/services/permission_service.dart';
import 'package:vaultflow/core/services/export_service.dart';
import 'package:vaultflow/core/services/sms_parser_service.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String? _syncingBankId;
  final TextEditingController _nameController = TextEditingController();

  final List<Map<String, dynamic>> _banks = [
    {
      'id': 'b1',
      'name': 'HDFC Platinum Vault',
      'number': '•••• •••• •••• 9845',
      'color': Colors.blue,
      'status': 'Synced',
    },
    {
      'id': 'b2',
      'name': 'ICICI Wealth Ledger',
      'number': '•••• •••• •••• 1278',
      'color': Colors.orange,
      'status': 'Synced',
    },
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _syncBank(String bankId, String bankName) async {
    HapticFeedback.mediumImpact();
    setState(() {
      _syncingBankId = bankId;
    });

    final permissionState = ref.read(permissionProvider);
    final smsParser = ref.read(smsParserServiceProvider);
    
    if (permissionState.hasSmsPermission) {
      try {
        // Read native SMS inbox messages
        final parsedTxns = await smsParser.readRecentSms(count: 100);
        
        // Filter messages belonging to HDFC or ICICI bank
        final bankQuery = bankName.toLowerCase();
        final isHdfc = bankQuery.contains('hdfc');
        final isIcici = bankQuery.contains('icici');
        
        final bankTxns = parsedTxns.where((parsed) {
          final bank = (parsed.bankName ?? '').toLowerCase();
          if (isHdfc && bank.contains('hdfc')) return true;
          if (isIcici && bank.contains('icici')) return true;
          return false;
        }).toList();

        // Safe delay for premium visual feedback
        await Future.delayed(const Duration(milliseconds: 1400));
        
        int importedCount = 0;
        final notifier = ref.read(transactionNotifierProvider.notifier);
        
        for (final txn in bankTxns) {
          final success = await notifier.addFromParsedSource(
            amount: txn.amount,
            merchant: txn.merchant,
            category: txn.category,
            isIncome: txn.isIncome,
            source: 'sms',
            bankName: txn.bankName,
            upiId: txn.upiId,
            tags: [...txn.tags, 'manual-sync'],
            date: txn.date,
          );
          if (success) {
            importedCount++;
          }
        }
        
        if (mounted) {
          setState(() {
            _syncingBankId = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppTheme.elevatedCardBg,
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppTheme.income, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Synced with $bankName successfully! Imported $importedCount new transactions from SMS feeds.',
                      style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _syncingBankId = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppTheme.elevatedCardBg,
              content: Text('Sync anomaly: $e', style: const TextStyle(color: AppTheme.expense)),
            ),
          );
        }
      }
    } else {
      // Mock syncing latency fallback if permissions not enabled
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) {
          setState(() {
            _syncingBankId = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppTheme.elevatedCardBg,
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppTheme.income, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Mock Sync successful! Enable SMS Parsing under system settings to parse real bank feeds.',
                      style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      });
    }
  }

  void _editNameDialog(String currentName) {
    _nameController.text = currentName;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.elevatedCardBg,
        title: const Text('Update Profile Name', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: TextFormField(
          controller: _nameController,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: const InputDecoration(
            labelText: 'Display Name',
            labelStyle: TextStyle(color: AppTheme.textSecondary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCyan),
            onPressed: () async {
              final name = _nameController.text.trim();
              if (name.isNotEmpty) {
                await ref.read(settingsNotifierProvider.notifier).setUserName(name);
                HapticFeedback.mediumImpact();
              }
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Save', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsNotifierProvider);
    final permissionState = ref.watch(permissionProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Security & Profile',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppTheme.textPrimary),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Ambient purple light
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
              return SafeArea(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  children: [
                    // Avatar Profile Card with Hero tag
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () => _editNameDialog(settings.userName),
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                const Hero(
                                  tag: 'profile-avatar',
                                  child: CircleAvatar(
                                    radius: 46,
                                    backgroundImage: NetworkImage(
                                      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppTheme.accentCyan,
                                  ),
                                  child: const Icon(Icons.edit, size: 12, color: AppTheme.textPrimary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            settings.userName.isNotEmpty ? settings.userName : 'Shirthik Sundar',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          Text(
                            'Premium Tier: Quantum VIP',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.accentCyan,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                  letterSpacing: 0.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Settings lists
                    Text(
                      'VAULT CORE SECURITY',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: 10,
                            letterSpacing: 1.5,
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),

                    // Face ID biometric switch
                    _buildToggleSetting(
                      Icons.fingerprint,
                      'Face ID Recognition',
                      'Enable biometric face unlock verification',
                      settings.faceIdEnabled,
                      (val) {
                        HapticFeedback.lightImpact();
                        ref.read(settingsNotifierProvider.notifier).toggleFaceId(val);
                      },
                    ),

                    // Theme Switcher
                    _buildToggleSetting(
                      Icons.dark_mode_outlined,
                      'Hologram Dark Theme',
                      'Toggle deep black dark mode layout assets',
                      settings.isDarkTheme,
                      (val) {
                        HapticFeedback.lightImpact();
                        ref.read(settingsNotifierProvider.notifier).setDarkTheme(val);
                      },
                    ),
                    const SizedBox(height: 28),

                    Text(
                      'SYSTEM PRIVACY & AUTO-TRACKING',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: 10,
                            letterSpacing: 1.5,
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildToggleSetting(
                      Icons.sms_outlined,
                      'SMS Transaction Parsing',
                      'Parse Indian bank SMS alerts in real-time',
                      permissionState.hasSmsPermission,
                      (val) => ref.read(permissionProvider.notifier).toggleSmsPermission(),
                    ),
                    _buildToggleSetting(
                      Icons.notifications_active_outlined,
                      'Push Notification Capture',
                      'Intercept GPay, Paytm and PhonePe push alerts',
                      permissionState.hasNotificationPermission,
                      (val) => ref.read(permissionProvider.notifier).toggleNotificationPermission(),
                    ),
                    _buildToggleSetting(
                      Icons.camera_alt_outlined,
                      'Holographic OCR Camera',
                      'Digitize billing receipts using visual scanners',
                      permissionState.hasCameraPermission,
                      (val) => ref.read(permissionProvider.notifier).toggleCameraPermission(),
                    ),
                    _buildToggleSetting(
                      Icons.sd_storage_outlined,
                      'Secure Vault Storage',
                      'Encrypt downloaded bank statements offline',
                      permissionState.hasStoragePermission,
                      (val) => ref.read(permissionProvider.notifier).toggleStoragePermission(),
                    ),
                    const SizedBox(height: 28),

                    // Linked Financial Institutions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'CONNECTED LEDGER BANKS',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontSize: 10,
                                letterSpacing: 1.5,
                                color: AppTheme.textSecondary,
                              ),
                        ),
                        Text(
                          'Tap card to sync',
                          style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _banks.length,
                      itemBuilder: (context, index) {
                        final bank = _banks[index];
                        final isSyncing = _syncingBankId == bank['id'];
                        return _buildBankCard(bank, isSyncing);
                      },
                    ),
                    const SizedBox(height: 28),

                    // Tactical Export button
                    GestureDetector(
                      onTap: () async {
                        HapticFeedback.heavyImpact();
                        try {
                          await ref.read(exportServiceProvider).backupAllData();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: AppTheme.income,
                                content: Text('Vault ledger backup successfully created & shared.'),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppTheme.expense,
                                content: Text('Backup failed: ${e.toString().replaceAll('Exception: ', '')}'),
                              ),
                            );
                          }
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppTheme.elevatedCardBg,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.download_rounded, color: AppTheme.accentLight, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Export Cryptographic Ledger',
                              style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSetting(IconData icon, String title, String desc, bool val, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppTheme.accent.withOpacity(0.1),
                ),
                child: Icon(icon, color: AppTheme.accentLight, size: 20),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          Switch(
            value: val,
            activeColor: AppTheme.accentCyan,
            inactiveTrackColor: AppTheme.border,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildBankCard(Map<String, dynamic> bank, bool isSyncing) {
    return GestureDetector(
      onTap: () => _syncBank(bank['id'], bank['name']),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              bank['color'].withOpacity(0.25),
              Colors.black.withOpacity(0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: isSyncing ? AppTheme.accentCyan : bank['color'].withOpacity(0.3),
            width: isSyncing ? 1.5 : 1.0,
          ),
          boxShadow: isSyncing ? AppTheme.premiumGlow(AppTheme.accentCyan, opacity: 0.15) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 26,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.amber.withOpacity(0.3),
                    border: Border.all(color: Colors.amber.withOpacity(0.5)),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bank['name'],
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: -0.2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bank['number'],
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, letterSpacing: 1.0),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                if (isSyncing)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentCyan),
                    ),
                  )
                else
                  const Icon(Icons.check_circle, color: AppTheme.income, size: 16),
                const SizedBox(width: 6),
                Text(
                  isSyncing ? 'Syncing...' : 'Synced',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSyncing ? AppTheme.accentCyan : AppTheme.income,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

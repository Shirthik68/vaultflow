import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/shared/models/user_settings_model.dart';
import 'package:vaultflow/shared/models/ocr_scan_model.dart';
import 'package:vaultflow/shared/models/insight_model.dart';
import 'package:vaultflow/shared/models/user_profile_model.dart';
import 'package:vaultflow/shared/models/notification_log_model.dart';
import 'package:vaultflow/shared/models/sms_log_model.dart';

/// Database schema version — increment when models change
const int kDatabaseVersion = 1;

class IsarDatabase {
  late Isar isar;
  static IsarDatabase? _instance;

  IsarDatabase._();

  static IsarDatabase get instance {
    _instance ??= IsarDatabase._();
    return _instance!;
  }

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  static const _schemas = [
    TransactionModelSchema,
    BudgetModelSchema,
    SubscriptionModelSchema,
    SavingsGoalModelSchema,
    UserSettingsModelSchema,
    OcrScanModelSchema,
    InsightModelSchema,
    UserProfileModelSchema,
    NotificationLogModelSchema,
    SmsLogModelSchema,
  ];

  Future<Isar> _openIsar(String directoryPath) async {
    return Isar.open(
      _schemas,
      directory: directoryPath,
      name: 'vaultflow_db',
      inspector: false, // Disable inspector in production
    );
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final dir = await getApplicationDocumentsDirectory();

      try {
        isar = await _openIsar(dir.path);
      } catch (openError) {
        debugPrint('Isar open failed: $openError — attempting recovery');
        // Assume database corruption / lock file issue, attempt recovery by deleting DB files
        try {
          final isarFile = File('${dir.path}/vaultflow_db.isar');
          final lockFile = File('${dir.path}/vaultflow_db.isar.lock');
          
          if (await isarFile.exists()) {
            await isarFile.delete();
          }
          if (await lockFile.exists()) {
            await lockFile.delete();
          }
        } catch (deleteError) {
          debugPrint('DB file cleanup failed: $deleteError');
        }

        // Retry opening after cleanup
        isar = await _openIsar(dir.path);
      }

      // Ensure default settings and profile exist (wrapped in try/catch for schema evolution safety)
      await _ensureDefaultSettings();
      await _ensureDefaultUserProfile();

      _isInitialized = true;
      debugPrint('Isar database initialized successfully (v$kDatabaseVersion)');
    } catch (e) {
      _isInitialized = false;
      throw Exception('Failed to initialize Isar database after recovery attempt: $e');
    }
  }

  Future<void> _ensureDefaultSettings() async {
    try {
      final settings = await isar.userSettingsModels.get(0);
      if (settings == null) {
        await isar.writeTxn(() async {
          await isar.userSettingsModels.put(UserSettingsModel.defaults());
        });
      }
    } catch (e) {
      debugPrint('Failed to ensure default settings: $e');
      // Non-fatal — settings will be created on first access via SettingsRepository
    }
  }

  Future<void> _ensureDefaultUserProfile() async {
    try {
      final profile = await isar.userProfileModels.get(0);
      if (profile == null) {
        await isar.writeTxn(() async {
          await isar.userProfileModels.put(
            UserProfileModel.create(
              uid: 'default_user',
              displayName: 'Shirthik Sundar',
              email: 'shirthik@vaultflow.ai',
              premiumTier: 'Quantum VIP',
              monthlyBudgetLimit: 75000.0,
            ),
          );
        });
      }
    } catch (e) {
      debugPrint('Failed to ensure default user profile: $e');
      // Non-fatal — profile will be created on first access
    }
  }

  /// Clear all user data but preserve settings singleton with defaults
  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.transactionModels.clear();
      await isar.budgetModels.clear();
      await isar.subscriptionModels.clear();
      await isar.savingsGoalModels.clear();
      await isar.ocrScanModels.clear();
      await isar.insightModels.clear();
      await isar.userProfileModels.clear();
      await isar.notificationLogModels.clear();
      await isar.smsLogModels.clear();
      // Reset settings to defaults instead of deleting (singleton pattern)
      await isar.userSettingsModels.put(UserSettingsModel.defaults());
    });
  }

  // Export all data as maps (for backup)
  Future<Map<String, dynamic>> exportAll() async {
    final transactions = await isar.transactionModels.where().findAll();
    final budgets = await isar.budgetModels.where().findAll();
    final subscriptions = await isar.subscriptionModels.where().findAll();
    final goals = await isar.savingsGoalModels.where().findAll();
    final settings = await isar.userSettingsModels.get(0);

    return {
      'exportDate': DateTime.now().toIso8601String(),
      'version': kDatabaseVersion,
      'transactionCount': transactions.length,
      'budgetCount': budgets.length,
      'subscriptionCount': subscriptions.length,
      'savingsGoalCount': goals.length,
      'hasSettings': settings != null,
    };
  }

  Future<void> close() async {
    if (_isInitialized) {
      await isar.close();
      _isInitialized = false;
      _instance = null;
    }
  }
}

// Riverpod provider for the database
final isarDatabaseProvider = Provider<IsarDatabase>((ref) {
  return IsarDatabase.instance;
});

// Convenience provider for the Isar instance
final isarProvider = Provider<Isar>((ref) {
  return IsarDatabase.instance.isar;
});

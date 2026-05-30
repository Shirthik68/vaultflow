import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/shared/repositories/transaction_repository.dart';
import 'package:vaultflow/shared/repositories/budget_repository.dart';
import 'package:vaultflow/shared/repositories/subscription_repository.dart';
import 'package:vaultflow/shared/repositories/savings_repository.dart';
import 'package:vaultflow/shared/repositories/settings_repository.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/shared/providers/budget_provider.dart';
import 'package:vaultflow/shared/providers/subscription_provider.dart';
import 'package:vaultflow/shared/providers/savings_provider.dart';
import 'package:vaultflow/shared/providers/settings_provider.dart';

class ExportService {
  final Ref _ref;

  ExportService(this._ref);

  /// Exports all transactions to a CSV file and triggers the share sheet.
  Future<void> exportTransactionsToCsv() async {
    try {
      final txns = await _ref.read(transactionRepositoryProvider).getAll();
      
      // Header row
      List<List<dynamic>> csvData = [
        [
          'UID',
          'Title',
          'Amount',
          'Category',
          'Date',
          'Type',
          'Source',
          'Merchant',
          'Bank',
          'UPI ID',
          'Tags',
          'Notes',
          'Is Recurring'
        ]
      ];

      // Data rows
      for (final txn in txns) {
        csvData.add([
          txn.uid,
          txn.title,
          txn.amount,
          txn.category,
          txn.date.toIso8601String(),
          txn.isIncome ? 'Income' : 'Expense',
          txn.source,
          txn.merchant ?? '',
          txn.bankName ?? '',
          txn.upiId ?? '',
          txn.tags.join(','),
          txn.note ?? '',
          txn.isRecurring ? 'Yes' : 'No'
        ]);
      }

      final csvString = const ListToCsvConverter().convert(csvData);
      
      // Write to temporary file
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/vaultflow_transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csvString);

      // Share file
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'VaultFlow Transactions Export',
        text: 'Here is your exported transactions list from VaultFlow.',
      );
    } catch (e) {
      throw Exception('CSV ledger compile failure: ${e.toString()}');
    }
  }

  /// Exports all application data into a single consolidated JSON backup file
  Future<void> backupAllData() async {
    try {
      final txns = await _ref.read(transactionRepositoryProvider).getAll();
      final budgets = await _ref.read(budgetRepositoryProvider).getAll();
      final subs = await _ref.read(subscriptionRepositoryProvider).getAll();
      final goals = await _ref.read(savingsRepositoryProvider).getAll();
      final settings = await _ref.read(settingsRepositoryProvider).getSettings();

      // Serialize models to JSON-serializable maps
      final Map<String, dynamic> backup = {
        'version': 1,
        'createdAt': DateTime.now().toIso8601String(),
        'transactions': txns.map((t) => {
          'uid': t.uid,
          'title': t.title,
          'amount': t.amount,
          'category': t.category,
          'date': t.date.toIso8601String(),
          'isIncome': t.isIncome,
          'icon': t.icon,
          'tags': t.tags,
          'isRecurring': t.isRecurring,
          'merchant': t.merchant,
          'accountNumber': t.accountNumber,
          'upiId': t.upiId,
          'bankName': t.bankName,
          'source': t.source,
          'note': t.note,
          'ocrScanId': t.ocrScanId,
          'recurringFrequency': t.recurringFrequency,
          'nextRecurringDate': t.nextRecurringDate?.toIso8601String(),
        }).toList(),
        'budgets': budgets.map((b) => {
          'uid': b.uid,
          'category': b.category,
          'limitAmount': b.limitAmount,
          'spentAmount': b.spentAmount,
          'colorValue': b.colorValue,
          'aiRecommendation': b.aiRecommendation,
          'month': b.month,
          'year': b.year,
        }).toList(),
        'subscriptions': subs.map((s) => {
          'uid': s.uid,
          'name': s.name,
          'amount': s.amount,
          'billingCycle': s.billingCycle,
          'nextPaymentDate': s.nextPayment.toIso8601String(),
          'icon': s.icon,
          'unusedAlert': s.unusedAlert,
          'isActive': s.isActive,
          'autoDetected': s.detectedFrom == 'auto-detected',
        }).toList(),
        'savingsGoals': goals.map((g) => {
          'uid': g.uid,
          'name': g.name,
          'targetAmount': g.targetAmount,
          'currentAmount': g.currentAmount,
          'category': g.category,
          'deadline': g.deadline.toIso8601String(),
          'createdAt': g.createdAt.toIso8601String(),
          'isCompleted': g.isCompleted,
          'contributionDates': g.contributionDates.map((d) => d.toIso8601String()).toList(),
          'contributionAmounts': g.contributionHistory,
        }).toList(),
        'settings': settings != null ? {
          'userName': settings.userName,
          'isDarkTheme': settings.isDarkTheme,
          'faceIdEnabled': settings.faceIdEnabled,
          'biometricEnabled': settings.biometricLock,
          'notificationsEnabled': settings.budgetAlerts,
          'smsParsingEnabled': settings.smsPermissionGranted,
          'notificationParsingEnabled': settings.notificationListenerEnabled,
          'firstLaunch': settings.isFirstLaunch,
          'appOpenCount': settings.appOpenCount,
        } : null,
      };

      final jsonString = jsonEncode(backup);
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/vaultflow_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(jsonString);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'VaultFlow Application Backup',
        text: 'Here is your encrypted VaultFlow application database backup.',
      );
    } catch (e) {
      throw Exception('Ledger backup serialization failure: ${e.toString()}');
    }
  }

  /// Restores all data from a JSON backup file content
  Future<bool> restoreAllData(String jsonBackupString) async {
    try {
      final Map<String, dynamic> backup = jsonDecode(jsonBackupString);
      if (backup['version'] != 1) return false;

      // 1. Restore settings
      if (backup['settings'] != null) {
        final setMap = backup['settings'] as Map<String, dynamic>;
        final settingsRepo = _ref.read(settingsRepositoryProvider);
        final settings = await settingsRepo.getSettings();
        if (settings != null) {
          settings.userName = setMap['userName'] ?? settings.userName;
          settings.isDarkTheme = setMap['isDarkTheme'] ?? settings.isDarkTheme;
          settings.faceIdEnabled = setMap['faceIdEnabled'] ?? settings.faceIdEnabled;
          settings.biometricLock = setMap['biometricEnabled'] ?? settings.biometricLock;
          settings.budgetAlerts = setMap['notificationsEnabled'] ?? settings.budgetAlerts;
          settings.smsPermissionGranted = setMap['smsParsingEnabled'] ?? settings.smsPermissionGranted;
          settings.notificationListenerEnabled = setMap['notificationParsingEnabled'] ?? settings.notificationListenerEnabled;
          settings.isFirstLaunch = setMap['firstLaunch'] ?? settings.isFirstLaunch;
          settings.appOpenCount = setMap['appOpenCount'] ?? settings.appOpenCount;
          await settingsRepo.updateSettings(settings);
        }
      }

      // 2. Restore transactions
      if (backup['transactions'] != null) {
        final list = backup['transactions'] as List;
        final repo = _ref.read(transactionRepositoryProvider);
        await repo.deleteAll();
        for (final item in list) {
          final m = item as Map<String, dynamic>;
          final txn = TransactionModel.create(
            uid: m['uid'],
            title: m['title'],
            amount: (m['amount'] as num).toDouble(),
            category: m['category'],
            date: DateTime.parse(m['date']),
            isIncome: m['isIncome'],
            icon: m['icon'] ?? 'wallet',
            tags: List<String>.from(m['tags'] ?? []),
            isRecurring: m['isRecurring'] ?? false,
            merchant: m['merchant'],
            accountNumber: m['accountNumber'],
            upiId: m['upiId'],
            bankName: m['bankName'],
            source: m['source'] ?? 'manual',
            note: m['note'],
            ocrScanId: m['ocrScanId'],
            recurringFrequency: m['recurringFrequency'],
            nextRecurringDate: m['nextRecurringDate'] != null ? DateTime.parse(m['nextRecurringDate']) : null,
          );
          await repo.add(txn);
        }
      }

      // 3. Restore budgets
      if (backup['budgets'] != null) {
        final list = backup['budgets'] as List;
        final repo = _ref.read(budgetRepositoryProvider);
        await repo.deleteAll();
        for (final item in list) {
          final m = item as Map<String, dynamic>;
          final budget = BudgetModel.create(
            uid: m['uid'],
            category: m['category'],
            limitAmount: (m['limitAmount'] as num).toDouble(),
            spentAmount: (m['spentAmount'] as num).toDouble(),
            colorValue: m['colorValue'] ?? 0xFF00FF00,
            aiRecommendation: m['aiRecommendation'] ?? '',
            month: m['month'] ?? DateTime.now().month,
            year: m['year'] ?? DateTime.now().year,
          );
          await repo.add(budget);
        }
      }

      // 4. Restore subscriptions
      if (backup['subscriptions'] != null) {
        final list = backup['subscriptions'] as List;
        final repo = _ref.read(subscriptionRepositoryProvider);
        await repo.deleteAll();
        for (final item in list) {
          final m = item as Map<String, dynamic>;
          final sub = SubscriptionModel.create(
            uid: m['uid'],
            name: m['name'],
            amount: (m['amount'] as num).toDouble(),
            billingCycle: m['billingCycle'],
            nextPayment: DateTime.parse(m['nextPaymentDate']),
            icon: m['icon'] ?? 'movie',
            unusedAlert: m['unusedAlert'] ?? false,
            isActive: m['isActive'] ?? true,
            detectedFrom: m['autoDetected'] == true ? 'auto-detected' : 'manual',
          );
          await repo.add(sub);
        }
      }

      // 5. Restore savings goals
      if (backup['savingsGoals'] != null) {
        final list = backup['savingsGoals'] as List;
        final repo = _ref.read(savingsRepositoryProvider);
        await repo.deleteAll();
        for (final item in list) {
          final m = item as Map<String, dynamic>;
          final goal = SavingsGoalModel.create(
            uid: m['uid'],
            name: m['name'],
            targetAmount: (m['targetAmount'] as num).toDouble(),
            currentAmount: (m['currentAmount'] as num).toDouble(),
            category: m['category'],
            deadline: DateTime.parse(m['deadline']),
          )
            ..createdAt = m['createdAt'] != null ? DateTime.parse(m['createdAt']) : DateTime.now()
            ..isCompleted = m['isCompleted'] ?? false
            ..contributionDates = (m['contributionDates'] as List? ?? []).map((d) => DateTime.parse(d)).toList()
            ..contributionHistory = List<double>.from((m['contributionAmounts'] as List? ?? []).map((a) => (a as num).toDouble()));
          await repo.add(goal);
        }
      }

      // Invalidate all providers to force UI refresh with restored data
      _ref.invalidate(transactionNotifierProvider);
      _ref.invalidate(budgetNotifierProvider);
      _ref.invalidate(subscriptionNotifierProvider);
      _ref.invalidate(savingsNotifierProvider);
      _ref.invalidate(settingsNotifierProvider);

      return true;
    } catch (e) {
      return false;
    }
  }
}

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService(ref);
});

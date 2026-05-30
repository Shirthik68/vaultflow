import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/repositories/transaction_repository.dart';
import 'package:vaultflow/core/services/developer_log_service.dart';

const _uuid = Uuid();

// ─── Main Transaction List Provider ──────────────────────────────

class TransactionNotifier extends AutoDisposeAsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() async {
    final repo = ref.watch(transactionRepositoryProvider);
    
    // Subscribe to Isar stream for real-time reactivity
    final subscription = repo.watchAll().listen((_) async {
      state = await AsyncValue.guard(() => repo.getAll());
    });
    ref.onDispose(() => subscription.cancel());
    
    return repo.getAll();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(transactionRepositoryProvider);
      return repo.getAll();
    });
  }

  Future<void> addTransaction({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
    required bool isIncome,
    String icon = 'wallet',
    List<String> tags = const [],
    bool isRecurring = false,
    String? merchant,
    String? accountNumber,
    String? upiId,
    String? bankName,
    String source = 'manual',
    String? note,
    String? ocrScanId,
    String? recurringFrequency,
    DateTime? nextRecurringDate,
  }) async {
    final repo = ref.read(transactionRepositoryProvider);
    final txn = TransactionModel.create(
      uid: _uuid.v4(),
      title: title,
      amount: amount,
      category: category,
      date: date,
      isIncome: isIncome,
      icon: icon,
      tags: tags,
      isRecurring: isRecurring,
      merchant: merchant,
      accountNumber: accountNumber,
      upiId: upiId,
      bankName: bankName,
      source: source,
      note: note,
      ocrScanId: ocrScanId,
      recurringFrequency: recurringFrequency,
      nextRecurringDate: nextRecurringDate,
    );

    await repo.add(txn);
    ref.read(developerLogProvider.notifier).log('DATABASE', 'Inserted transaction: ${txn.title}, ₹${txn.amount} [source: ${txn.source}]');
    // Isar stream subscription automatically updates state and all derived providers
  }

  Future<void> updateTransaction(TransactionModel txn) async {
    final repo = ref.read(transactionRepositoryProvider);
    await repo.update(txn);
    ref.read(developerLogProvider.notifier).log('DATABASE', 'Updated transaction: ${txn.title}, ID: ${txn.id}');
  }

  Future<void> deleteTransaction(int id) async {
    final repo = ref.read(transactionRepositoryProvider);
    await repo.delete(id);
    ref.read(developerLogProvider.notifier).log('DATABASE', 'Deleted transaction with ID: $id');
  }

  Future<bool> addFromParsedSource({
    required double amount,
    required String merchant,
    required String category,
    required bool isIncome,
    required String source,
    String? bankName,
    String? upiId,
    List<String> tags = const [],
    DateTime? date,
  }) async {
    final repo = ref.read(transactionRepositoryProvider);
    final txnDate = date ?? DateTime.now();

    // Check for duplicates
    final isDup = await repo.isDuplicate(amount, merchant, txnDate);
    if (isDup) return false;

    await addTransaction(
      title: merchant,
      amount: amount,
      category: category,
      date: txnDate,
      isIncome: isIncome,
      icon: _getCategoryIcon(category),
      tags: tags,
      merchant: merchant,
      bankName: bankName,
      upiId: upiId,
      source: source,
    );
    return true;
  }

  String _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food & dining':
        return 'restaurant';
      case 'transport':
        return 'directions_car';
      case 'subscriptions':
        return 'movie';
      case 'investments':
        return 'trending_up';
      case 'utilities':
        return 'router';
      case 'income':
        return 'wallet';
      case 'shopping':
        return 'shopping_basket';
      default:
        return 'wallet';
    }
  }
}

final transactionNotifierProvider =
    AutoDisposeAsyncNotifierProvider<TransactionNotifier, List<TransactionModel>>(
  TransactionNotifier.new,
);

// ─── Helper: get current month date range (inclusive boundaries) ─
DateTime _currentMonthStart() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, 1);
}

DateTime _currentMonthEnd() {
  final now = DateTime.now();
  return DateTime(now.year, now.month + 1, 0, 23, 59, 59);
}

bool _isInCurrentMonth(DateTime date) {
  final start = _currentMonthStart();
  final end = _currentMonthEnd();
  // Inclusive on both sides: date >= start && date <= end
  return !date.isBefore(start) && !date.isAfter(end);
}

// ─── Derived Providers ──────────────────────────────────────────

final balanceProvider = AutoDisposeFutureProvider<double>((ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);
  double income = 0.0;
  double expense = 0.0;
  for (final txn in txns) {
    if (txn.isIncome) {
      income += txn.amount;
    } else {
      expense += txn.amount;
    }
  }
  return income - expense;
});

final totalIncomeProvider = AutoDisposeFutureProvider<double>((ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);
  double total = 0.0;
  for (final txn in txns) {
    if (txn.isIncome && _isInCurrentMonth(txn.date)) {
      total += txn.amount;
    }
  }
  return total;
});

final totalExpenseProvider = AutoDisposeFutureProvider<double>((ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);
  double total = 0.0;
  for (final txn in txns) {
    if (!txn.isIncome && _isInCurrentMonth(txn.date)) {
      total += txn.amount;
    }
  }
  return total;
});

final recentTransactionsProvider = AutoDisposeFutureProvider<List<TransactionModel>>((ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);
  final sorted = List<TransactionModel>.from(txns)
    ..sort((a, b) => b.date.compareTo(a.date));
  return sorted.take(5).toList();
});

final categoryBreakdownProvider = AutoDisposeFutureProvider<Map<String, double>>((ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);

  final breakdown = <String, double>{};
  for (final txn in txns) {
    if (!txn.isIncome && _isInCurrentMonth(txn.date)) {
      breakdown[txn.category] = (breakdown[txn.category] ?? 0.0) + txn.amount;
    }
  }
  return breakdown;
});

final weeklySpendingProvider = AutoDisposeFutureProvider<List<double>>((ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);
  final now = DateTime.now();
  // Align to Monday of current week
  final weekStart = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
  
  final dailySpending = List<double>.filled(7, 0.0);
  for (final txn in txns) {
    if (!txn.isIncome) {
      final daysDiff = txn.date.difference(weekStart).inDays;
      if (daysDiff >= 0 && daysDiff < 7) {
        dailySpending[daysDiff] += txn.amount;
      }
    }
  }
  return dailySpending;
});

final monthlyTotalsProvider = AutoDisposeFutureProvider<Map<String, double>>((ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);
  final now = DateTime.now();
  final totals = <String, double>{};

  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  for (int i = 0; i < 6; i++) {
    final targetMonthDate = DateTime(now.year, now.month - i, 1);
    final monthStart = DateTime(targetMonthDate.year, targetMonthDate.month, 1);
    final monthEnd = DateTime(targetMonthDate.year, targetMonthDate.month + 1, 0, 23, 59, 59);
    final monthName = months[(monthStart.month - 1) % 12];

    double monthlyExpense = 0.0;
    for (final txn in txns) {
      if (!txn.isIncome && !txn.date.isBefore(monthStart) && !txn.date.isAfter(monthEnd)) {
        monthlyExpense += txn.amount;
      }
    }
    totals[monthName] = monthlyExpense;
  }
  return totals;
});

final transactionSearchProvider = AutoDisposeFutureProvider.family<List<TransactionModel>, String>((ref, query) async {
  if (query.isEmpty) return [];
  final txns = await ref.watch(transactionNotifierProvider.future);
  final lowerQuery = query.toLowerCase();
  return txns.where((txn) =>
    txn.title.toLowerCase().contains(lowerQuery) ||
    txn.category.toLowerCase().contains(lowerQuery) ||
    (txn.merchant?.toLowerCase().contains(lowerQuery) ?? false) ||
    txn.tags.any((t) => t.toLowerCase().contains(lowerQuery))
  ).toList();
});

final transactionCountProvider = AutoDisposeFutureProvider<int>((ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);
  return txns.length;
});

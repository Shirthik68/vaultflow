import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/core/database/isar_database.dart';

class TransactionRepository {
  final Isar _isar;

  TransactionRepository(this._isar);

  // ─── CRUD ────────────────────────────────────────────────────────

  Future<List<TransactionModel>> getAll() async {
    return _isar.transactionModels.where().sortByDateDesc().findAll();
  }

  Future<TransactionModel?> getByUid(String uid) async {
    return _isar.transactionModels.filter().uidEqualTo(uid).findFirst();
  }

  Future<TransactionModel?> getById(int id) async {
    return _isar.transactionModels.get(id);
  }

  Future<int> add(TransactionModel transaction) async {
    late int id;
    await _isar.writeTxn(() async {
      id = await _isar.transactionModels.put(transaction);
    });
    return id;
  }

  Future<void> update(TransactionModel transaction) async {
    transaction.updatedAt = DateTime.now();
    await _isar.writeTxn(() async {
      await _isar.transactionModels.put(transaction);
    });
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _isar.transactionModels.delete(id);
    });
  }

  Future<void> deleteByUid(String uid) async {
    await _isar.writeTxn(() async {
      await _isar.transactionModels.filter().uidEqualTo(uid).deleteAll();
    });
  }

  Future<void> deleteAll() async {
    await _isar.writeTxn(() async {
      await _isar.transactionModels.clear();
    });
  }

  // ─── QUERIES ─────────────────────────────────────────────────────

  Future<List<TransactionModel>> getByDateRange(DateTime start, DateTime end) async {
    return _isar.transactionModels
        .filter()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionModel>> getByCategory(String category) async {
    return _isar.transactionModels
        .filter()
        .categoryEqualTo(category)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionModel>> getBySource(String source) async {
    return _isar.transactionModels
        .filter()
        .sourceEqualTo(source)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionModel>> search(String query) async {
    final lowerQuery = query.toLowerCase();
    return _isar.transactionModels
        .filter()
        .titleContains(lowerQuery, caseSensitive: false)
        .or()
        .categoryContains(lowerQuery, caseSensitive: false)
        .or()
        .tagsElementContains(lowerQuery, caseSensitive: false)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<TransactionModel>> getRecent({int limit = 10}) async {
    return _isar.transactionModels
        .where()
        .sortByDateDesc()
        .limit(limit)
        .findAll();
  }

  Future<List<TransactionModel>> getRecurring() async {
    return _isar.transactionModels
        .filter()
        .isRecurringEqualTo(true)
        .sortByDateDesc()
        .findAll();
  }

  // ─── AGGREGATION ─────────────────────────────────────────────────

  Future<double> getTotalIncome({DateTime? start, DateTime? end}) async {
    var query = _isar.transactionModels.filter().isIncomeEqualTo(true);
    if (start != null && end != null) {
      query = query.dateBetween(start, end);
    }
    return query.amountProperty().sum();
  }

  Future<double> getTotalExpense({DateTime? start, DateTime? end}) async {
    var query = _isar.transactionModels.filter().isIncomeEqualTo(false);
    if (start != null && end != null) {
      query = query.dateBetween(start, end);
    }
    return query.amountProperty().sum();
  }

  Future<double> getBalance() async {
    final income = await getTotalIncome();
    final expense = await getTotalExpense();
    return income - expense;
  }

  Future<Map<String, double>> getCategoryBreakdown({DateTime? start, DateTime? end}) async {
    var query = _isar.transactionModels.filter().isIncomeEqualTo(false);
    if (start != null && end != null) {
      query = query.dateBetween(start, end);
    }
    final results = await query.findAll();

    final breakdown = <String, double>{};
    for (final txn in results) {
      breakdown[txn.category] = (breakdown[txn.category] ?? 0.0) + txn.amount;
    }
    return breakdown;
  }

  Future<Map<String, double>> getMonthlyTotals({int months = 6}) async {
    final now = DateTime.now();
    final totals = <String, double>{};

    for (int i = 0; i < months; i++) {
      final monthStart = DateTime(now.year, now.month - i, 1);
      final monthEnd = DateTime(now.year, now.month - i + 1, 0, 23, 59, 59);
      final monthName = _getMonthName(monthStart.month);

      final expense = await getTotalExpense(start: monthStart, end: monthEnd);
      totals[monthName] = expense;
    }
    return totals;
  }

  Future<List<double>> getDailySpendingForWeek() async {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final dailySpending = <double>[];

    for (int i = 0; i < 7; i++) {
      final dayStart = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      final dayEnd = dayStart.add(const Duration(days: 1));
      final expense = await getTotalExpense(start: dayStart, end: dayEnd);
      dailySpending.add(expense);
    }
    return dailySpending;
  }

  Future<double> getSpentInCategory(String category, {DateTime? start, DateTime? end}) async {
    var query = _isar.transactionModels
        .filter()
        .isIncomeEqualTo(false)
        .categoryEqualTo(category);
    if (start != null && end != null) {
      query = query.dateBetween(start, end);
    }
    final results = await query.findAll();
    return results.fold<double>(0.0, (sum, txn) => sum + txn.amount);
  }

  // ─── DUPLICATE DETECTION ─────────────────────────────────────────

  Future<bool> isDuplicate(double amount, String? merchant, DateTime date) async {
    final windowStart = date.subtract(const Duration(minutes: 10));
    final windowEnd = date.add(const Duration(minutes: 10));

    final query = _isar.transactionModels
        .filter()
        .amountEqualTo(amount)
        .dateBetween(windowStart, windowEnd);

    if (merchant != null && merchant.isNotEmpty) {
      final results = await query.findAll();
      final lowerMerchant = merchant.toLowerCase();
      return results.any((txn) =>
          txn.title.toLowerCase() == lowerMerchant ||
          (txn.merchant?.toLowerCase() ?? '') == lowerMerchant ||
          txn.title.toLowerCase().contains(lowerMerchant) ||
          (txn.merchant?.toLowerCase().contains(lowerMerchant) ?? false));
    }

    return (await query.count()) > 0;
  }

  // ─── COUNT ───────────────────────────────────────────────────────

  Future<int> count() async {
    return _isar.transactionModels.count();
  }

  // ─── STREAM (REACTIVE) ──────────────────────────────────────────

  Stream<void> watchAll() {
    return _isar.transactionModels.watchLazy();
  }

  // ─── HELPERS ─────────────────────────────────────────────────────

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[(month - 1) % 12];
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return TransactionRepository(isar);
});

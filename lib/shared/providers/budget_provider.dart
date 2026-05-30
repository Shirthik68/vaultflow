import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/repositories/budget_repository.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';

const _uuid = Uuid();

class BudgetNotifier extends AutoDisposeAsyncNotifier<List<BudgetModel>> {
  /// Guard flag to prevent infinite rebuild loops when updating spent amounts
  bool _isUpdatingSpent = false;

  @override
  Future<List<BudgetModel>> build() async {
    final repo = ref.watch(budgetRepositoryProvider);
    
    // Subscribe to budget collection changes (add/delete/edit by user)
    // but NOT to spent-amount updates we trigger ourselves
    final budgetSub = repo.watchAll().listen((_) async {
      if (!_isUpdatingSpent) {
        ref.invalidateSelf();
      }
    });
    ref.onDispose(() => budgetSub.cancel());

    // Watch transaction updates so budgets automatically recalculate spent amounts
    final txns = await ref.watch(transactionNotifierProvider.future);
    
    final budgets = await repo.getAll();
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    // Calculate spent amounts and collect budgets that need updating
    final List<BudgetModel> budgetsToUpdate = [];
    for (final budget in budgets) {
      double spent = 0.0;
      for (final txn in txns) {
        if (!txn.isIncome && txn.category.toLowerCase() == budget.category.toLowerCase() &&
            !txn.date.isBefore(monthStart) && txn.date.isBefore(monthEnd)) {
          spent += txn.amount;
        }
      }
      
      if ((budget.spentAmount - spent).abs() > 0.01) {
        budget.spentAmount = spent;
        budgetsToUpdate.add(budget);
      }
    }

    // Batch update all changed budgets in a single transaction, with guard flag
    if (budgetsToUpdate.isNotEmpty) {
      _isUpdatingSpent = true;
      try {
        await repo.batchUpdate(budgetsToUpdate);
      } catch (e) {
        debugPrint('Budget spent update failed: $e');
      } finally {
        _isUpdatingSpent = false;
      }
    }

    return budgets;
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }

  Future<void> addBudget({
    required String category,
    required double limitAmount,
    required int colorValue,
    String? aiRecommendation,
  }) async {
    final repo = ref.read(budgetRepositoryProvider);

    // Check if category already exists
    final existing = await repo.getByCategory(category);
    if (existing != null) return;

    final budget = BudgetModel.create(
      uid: _uuid.v4(),
      category: category,
      limitAmount: limitAmount,
      colorValue: colorValue,
      aiRecommendation: aiRecommendation,
    );

    await repo.add(budget);
  }

  Future<void> updateBudget(BudgetModel budget) async {
    final repo = ref.read(budgetRepositoryProvider);
    await repo.update(budget);
  }

  Future<void> deleteBudget(int id) async {
    final repo = ref.read(budgetRepositoryProvider);
    await repo.delete(id);
  }

  Future<void> resetMonthly() async {
    final repo = ref.read(budgetRepositoryProvider);
    await repo.resetMonthly();
  }
}

final budgetNotifierProvider =
    AutoDisposeAsyncNotifierProvider<BudgetNotifier, List<BudgetModel>>(
  BudgetNotifier.new,
);

final overBudgetProvider = AutoDisposeFutureProvider<List<BudgetModel>>((ref) async {
  final budgets = await ref.watch(budgetNotifierProvider.future);
  return budgets.where((b) => b.isOverBudget).toList();
});

final nearLimitBudgetProvider = AutoDisposeFutureProvider<List<BudgetModel>>((ref) async {
  final budgets = await ref.watch(budgetNotifierProvider.future);
  return budgets.where((b) => b.isNearLimit && !b.isOverBudget).toList();
});

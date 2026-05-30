import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/core/database/isar_database.dart';

class BudgetRepository {
  final Isar _isar;

  BudgetRepository(this._isar);

  Future<List<BudgetModel>> getAll() async {
    return _isar.budgetModels.where().findAll();
  }

  Future<BudgetModel?> getByUid(String uid) async {
    return _isar.budgetModels.filter().uidEqualTo(uid).findFirst();
  }

  Future<BudgetModel?> getByCategory(String category) async {
    return _isar.budgetModels.filter().categoryEqualTo(category).findFirst();
  }

  Future<List<BudgetModel>> getCurrentMonthBudgets() async {
    final now = DateTime.now();
    return _isar.budgetModels
        .filter()
        .monthEqualTo(now.month)
        .yearEqualTo(now.year)
        .findAll();
  }

  Future<int> add(BudgetModel budget) async {
    late int id;
    await _isar.writeTxn(() async {
      id = await _isar.budgetModels.put(budget);
    });
    return id;
  }

  Future<void> update(BudgetModel budget) async {
    budget.updatedAt = DateTime.now();
    await _isar.writeTxn(() async {
      await _isar.budgetModels.put(budget);
    });
  }

  Future<void> updateSpent(String category, double newSpent) async {
    final budget = await getByCategory(category);
    if (budget != null) {
      budget.spentAmount = newSpent;
      budget.updatedAt = DateTime.now();
      await _isar.writeTxn(() async {
        await _isar.budgetModels.put(budget);
      });
    }
  }

  Future<void> addToSpent(String category, double amount) async {
    final budget = await getByCategory(category);
    if (budget != null) {
      budget.spentAmount += amount;
      budget.updatedAt = DateTime.now();
      await _isar.writeTxn(() async {
        await _isar.budgetModels.put(budget);
      });
    }
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _isar.budgetModels.delete(id);
    });
  }

  Future<void> deleteByUid(String uid) async {
    await _isar.writeTxn(() async {
      await _isar.budgetModels.filter().uidEqualTo(uid).deleteAll();
    });
  }

  Future<void> deleteAll() async {
    await _isar.writeTxn(() async {
      await _isar.budgetModels.clear();
    });
  }

  Future<List<BudgetModel>> getOverBudget() async {
    final all = await getAll();
    return all.where((b) => b.isOverBudget).toList();
  }

  Future<List<BudgetModel>> getNearLimit() async {
    final all = await getAll();
    return all.where((b) => b.isNearLimit && !b.isOverBudget).toList();
  }

  Future<void> resetMonthly() async {
    final now = DateTime.now();
    final budgets = await getAll();
    await _isar.writeTxn(() async {
      for (final budget in budgets) {
        budget.spentAmount = 0.0;
        budget.month = now.month;
        budget.year = now.year;
        budget.updatedAt = now;
        await _isar.budgetModels.put(budget);
      }
    });
  }

  /// Batch update multiple budgets in a single Isar write transaction
  /// to minimize stream notification events
  Future<void> batchUpdate(List<BudgetModel> budgets) async {
    if (budgets.isEmpty) return;
    final now = DateTime.now();
    await _isar.writeTxn(() async {
      for (final budget in budgets) {
        budget.updatedAt = now;
        await _isar.budgetModels.put(budget);
      }
    });
  }

  Stream<void> watchAll() {
    return _isar.budgetModels.watchLazy();
  }
}

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return BudgetRepository(isar);
});

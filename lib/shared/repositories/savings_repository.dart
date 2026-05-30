import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/core/database/isar_database.dart';

class SavingsRepository {
  final Isar _isar;

  SavingsRepository(this._isar);

  Future<List<SavingsGoalModel>> getAll() async {
    return _isar.savingsGoalModels.where().findAll();
  }

  Future<List<SavingsGoalModel>> getActive() async {
    return _isar.savingsGoalModels.filter().isCompletedEqualTo(false).findAll();
  }

  Future<SavingsGoalModel?> getByUid(String uid) async {
    return _isar.savingsGoalModels.filter().uidEqualTo(uid).findFirst();
  }

  Future<int> add(SavingsGoalModel goal) async {
    late int id;
    await _isar.writeTxn(() async {
      id = await _isar.savingsGoalModels.put(goal);
    });
    return id;
  }

  Future<void> update(SavingsGoalModel goal) async {
    goal.updatedAt = DateTime.now();
    await _isar.writeTxn(() async {
      await _isar.savingsGoalModels.put(goal);
    });
  }

  Future<void> addContribution(String uid, double amount) async {
    final goal = await getByUid(uid);
    if (goal == null) return;

    goal.currentAmount += amount;
    goal.contributionHistory = [...goal.contributionHistory, amount];
    goal.contributionDates = [...goal.contributionDates, DateTime.now()];
    goal.updatedAt = DateTime.now();

    if (goal.currentAmount >= goal.targetAmount) {
      goal.isCompleted = true;
    }

    await _isar.writeTxn(() async {
      await _isar.savingsGoalModels.put(goal);
    });
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _isar.savingsGoalModels.delete(id);
    });
  }

  Future<void> deleteByUid(String uid) async {
    await _isar.writeTxn(() async {
      await _isar.savingsGoalModels.filter().uidEqualTo(uid).deleteAll();
    });
  }

  Future<void> deleteAll() async {
    await _isar.writeTxn(() async {
      await _isar.savingsGoalModels.clear();
    });
  }

  Future<double> getTotalSaved() async {
    final goals = await getAll();
    return goals.fold<double>(0.0, (sum, g) => sum + g.currentAmount);
  }

  Future<double> getTotalTarget() async {
    final goals = await getActive();
    return goals.fold<double>(0.0, (sum, g) => sum + g.targetAmount);
  }

  Future<List<SavingsGoalModel>> getExpiringSoon({int days = 30}) async {
    final cutoff = DateTime.now().add(Duration(days: days));
    return _isar.savingsGoalModels
        .filter()
        .isCompletedEqualTo(false)
        .deadlineLessThan(cutoff)
        .findAll();
  }

  Stream<void> watchAll() {
    return _isar.savingsGoalModels.watchLazy();
  }
}

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return SavingsRepository(isar);
});

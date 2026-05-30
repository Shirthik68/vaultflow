import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vaultflow/shared/models/savings_goal_model.dart';
import 'package:vaultflow/shared/repositories/savings_repository.dart';

const _uuid = Uuid();

class SavingsNotifier extends AutoDisposeAsyncNotifier<List<SavingsGoalModel>> {
  @override
  Future<List<SavingsGoalModel>> build() async {
    final repo = ref.watch(savingsRepositoryProvider);
    
    // Subscribe to Isar stream for real-time reactivity
    final sub = repo.watchAll().listen((_) async {
      state = await AsyncValue.guard(() => repo.getAll());
    });
    ref.onDispose(() => sub.cancel());

    return repo.getAll();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }

  Future<void> addGoal({
    required String name,
    required double targetAmount,
    double currentAmount = 0.0,
    required String category,
    required DateTime deadline,
  }) async {
    final repo = ref.read(savingsRepositoryProvider);
    final goal = SavingsGoalModel.create(
      uid: _uuid.v4(),
      name: name,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      category: category,
      deadline: deadline,
    );

    await repo.add(goal);
  }

  Future<void> updateGoal(SavingsGoalModel goal) async {
    final repo = ref.read(savingsRepositoryProvider);
    await repo.update(goal);
  }

  Future<void> deleteGoal(int id) async {
    final repo = ref.read(savingsRepositoryProvider);
    await repo.delete(id);
  }

  Future<void> contribute(String uid, double amount) async {
    final repo = ref.read(savingsRepositoryProvider);
    await repo.addContribution(uid, amount);
  }
}

final savingsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<SavingsNotifier, List<SavingsGoalModel>>(
  SavingsNotifier.new,
);

final totalSavedProvider = AutoDisposeFutureProvider<double>((ref) async {
  final goals = await ref.watch(savingsNotifierProvider.future);
  return goals.fold<double>(0.0, (sum, g) => sum + g.currentAmount);
});

final totalTargetProvider = AutoDisposeFutureProvider<double>((ref) async {
  final goals = await ref.watch(savingsNotifierProvider.future);
  return goals.where((g) => !g.isCompleted).fold<double>(0.0, (sum, g) => sum + g.targetAmount);
});

final expiringSoonGoalsProvider =
    AutoDisposeFutureProvider<List<SavingsGoalModel>>((ref) async {
  final goals = await ref.watch(savingsNotifierProvider.future);
  final cutoff = DateTime.now().add(const Duration(days: 30));
  return goals.where((g) => !g.isCompleted && g.deadline.isBefore(cutoff)).toList();
});

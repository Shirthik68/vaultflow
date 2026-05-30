import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/repositories/subscription_repository.dart';

const _uuid = Uuid();

class SubscriptionNotifier extends AutoDisposeAsyncNotifier<List<SubscriptionModel>> {
  @override
  Future<List<SubscriptionModel>> build() async {
    final repo = ref.watch(subscriptionRepositoryProvider);
    
    // Subscribe to Isar stream for real-time reactivity
    final subscription = repo.watchAll().listen((_) async {
      state = await AsyncValue.guard(() => repo.getActive());
    });
    ref.onDispose(() => subscription.cancel());
    
    return repo.getActive();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }

  Future<void> addSubscription({
    required String name,
    required double amount,
    required String billingCycle,
    required DateTime nextPayment,
    String icon = 'subscriptions',
    String? category,
    String detectedFrom = 'manual',
  }) async {
    final repo = ref.read(subscriptionRepositoryProvider);

    // Check if subscription with same name exists
    final existing = await repo.getByName(name);
    if (existing != null) return;

    final sub = SubscriptionModel.create(
      uid: _uuid.v4(),
      name: name,
      amount: amount,
      billingCycle: billingCycle,
      nextPayment: nextPayment,
      icon: icon,
      category: category,
      detectedFrom: detectedFrom,
    );

    await repo.add(sub);
  }

  Future<void> updateSubscription(SubscriptionModel sub) async {
    final repo = ref.read(subscriptionRepositoryProvider);
    await repo.update(sub);
  }

  Future<void> deleteSubscription(int id) async {
    final repo = ref.read(subscriptionRepositoryProvider);
    await repo.delete(id);
  }

  Future<void> deleteByUid(String uid) async {
    final repo = ref.read(subscriptionRepositoryProvider);
    await repo.deleteByUid(uid);
  }

  Future<void> markUnused(String uid, bool unused) async {
    final repo = ref.read(subscriptionRepositoryProvider);
    final sub = await repo.getByUid(uid);
    if (sub != null) {
      sub.unusedAlert = unused;
      await repo.update(sub);
    }
  }

  Future<void> deactivate(String uid) async {
    final repo = ref.read(subscriptionRepositoryProvider);
    final sub = await repo.getByUid(uid);
    if (sub != null) {
      sub.isActive = false;
      await repo.update(sub);
    }
  }
}

final subscriptionNotifierProvider =
    AutoDisposeAsyncNotifierProvider<SubscriptionNotifier, List<SubscriptionModel>>(
  SubscriptionNotifier.new,
);

final upcomingSubscriptionsProvider =
    AutoDisposeFutureProvider<List<SubscriptionModel>>((ref) async {
  final subs = await ref.watch(subscriptionNotifierProvider.future);
  final now = DateTime.now();
  final cutoff = now.add(const Duration(days: 7));
  final upcoming = subs.where((s) => s.isActive && s.nextPayment.isAfter(now) && s.nextPayment.isBefore(cutoff)).toList();
  upcoming.sort((a, b) => a.nextPayment.compareTo(b.nextPayment));
  return upcoming;
});

final totalMonthlySubSpendProvider = AutoDisposeFutureProvider<double>((ref) async {
  final subs = await ref.watch(subscriptionNotifierProvider.future);
  double total = 0;
  for (final sub in subs) {
    if (sub.isActive) {
      switch (sub.billingCycle.toLowerCase()) {
        case 'monthly':
          total += sub.amount;
          break;
        case 'quarterly':
          total += sub.amount / 3;
          break;
        case 'yearly':
          total += sub.amount / 12;
          break;
      }
    }
  }
  return total;
});

final totalYearlySubSpendProvider = AutoDisposeFutureProvider<double>((ref) async {
  final subs = await ref.watch(subscriptionNotifierProvider.future);
  return subs.where((s) => s.isActive).fold<double>(0.0, (sum, sub) => sum + sub.yearlyAmount);
});

final unusedSubscriptionsProvider =
    AutoDisposeFutureProvider<List<SubscriptionModel>>((ref) async {
  final subs = await ref.watch(subscriptionNotifierProvider.future);
  return subs.where((s) => s.unusedAlert && s.isActive).toList();
});

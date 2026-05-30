import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/core/database/isar_database.dart';

class SubscriptionRepository {
  final Isar _isar;

  SubscriptionRepository(this._isar);

  Future<List<SubscriptionModel>> getAll() async {
    return _isar.subscriptionModels.where().findAll();
  }

  Future<List<SubscriptionModel>> getActive() async {
    return _isar.subscriptionModels.filter().isActiveEqualTo(true).findAll();
  }

  Future<SubscriptionModel?> getByUid(String uid) async {
    return _isar.subscriptionModels.filter().uidEqualTo(uid).findFirst();
  }

  Future<SubscriptionModel?> getByName(String name) async {
    return _isar.subscriptionModels
        .filter()
        .nameContains(name, caseSensitive: false)
        .findFirst();
  }

  Future<int> add(SubscriptionModel subscription) async {
    late int id;
    await _isar.writeTxn(() async {
      id = await _isar.subscriptionModels.put(subscription);
    });
    return id;
  }

  Future<void> update(SubscriptionModel subscription) async {
    subscription.updatedAt = DateTime.now();
    await _isar.writeTxn(() async {
      await _isar.subscriptionModels.put(subscription);
    });
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _isar.subscriptionModels.delete(id);
    });
  }

  Future<void> deleteByUid(String uid) async {
    await _isar.writeTxn(() async {
      await _isar.subscriptionModels.filter().uidEqualTo(uid).deleteAll();
    });
  }

  Future<void> deleteAll() async {
    await _isar.writeTxn(() async {
      await _isar.subscriptionModels.clear();
    });
  }

  Future<List<SubscriptionModel>> getUpcoming({int days = 7}) async {
    final now = DateTime.now();
    final cutoff = now.add(Duration(days: days));
    return _isar.subscriptionModels
        .filter()
        .isActiveEqualTo(true)
        .nextPaymentBetween(now, cutoff)
        .sortByNextPayment()
        .findAll();
  }

  Future<List<SubscriptionModel>> getOverdue() async {
    final now = DateTime.now();
    return _isar.subscriptionModels
        .filter()
        .isActiveEqualTo(true)
        .nextPaymentLessThan(now)
        .findAll();
  }

  Future<List<SubscriptionModel>> getUnused() async {
    return _isar.subscriptionModels
        .filter()
        .unusedAlertEqualTo(true)
        .isActiveEqualTo(true)
        .findAll();
  }

  Future<double> getTotalMonthlySpend() async {
    final active = await getActive();
    double total = 0;
    for (final sub in active) {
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
    return total;
  }

  Future<double> getTotalYearlySpend() async {
    final active = await getActive();
    return active.fold<double>(0.0, (sum, sub) => sum + sub.yearlyAmount);
  }

  Stream<void> watchAll() {
    return _isar.subscriptionModels.watchLazy();
  }
}

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return SubscriptionRepository(isar);
});

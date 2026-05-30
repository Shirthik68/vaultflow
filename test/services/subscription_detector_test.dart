import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/services/subscription_detector_service.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/repositories/transaction_repository.dart';
import 'package:vaultflow/shared/repositories/subscription_repository.dart';

class FakeTransactionRepository implements TransactionRepository {
  final List<TransactionModel> txns;
  FakeTransactionRepository(this.txns);

  @override
  Future<List<TransactionModel>> getAll() async => txns;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSubscriptionRepository implements SubscriptionRepository {
  final List<SubscriptionModel> subs;
  FakeSubscriptionRepository(this.subs);

  @override
  Future<List<SubscriptionModel>> getAll() async => subs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('SubscriptionDetectorService Core Engine Tests', () {
    test('Detects monthly Netflix subscription (3 matching monthly intervals, consistent price)', () async {
      final now = DateTime.now();
      
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: 'Netflix Inc',
          amount: 649.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 5)),
          isIncome: false,
          merchant: 'Netflix Inc',
        ),
        TransactionModel.create(
          uid: 't2',
          title: 'Netflix Inc',
          amount: 649.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 35)),
          isIncome: false,
          merchant: 'Netflix Inc',
        ),
        TransactionModel.create(
          uid: 't3',
          title: 'Netflix Inc',
          amount: 649.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 65)),
          isIncome: false,
          merchant: 'Netflix Inc',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(FakeTransactionRepository(transactions)),
          subscriptionRepositoryProvider.overrideWithValue(FakeSubscriptionRepository([])),
        ],
      );

      final detector = container.read(subscriptionDetectorServiceProvider);
      final candidates = await detector.detectSubscriptions();

      expect(candidates, hasLength(1));
      final cand = candidates.first;
      expect(cand.name, equals('Netflix')); // Premium mapped service name
      expect(cand.amount, equals(649.0));
      expect(cand.billingCycle, equals('Monthly'));
      expect(cand.icon, equals('movie'));
    });

    test('Rejects candidate with only one transaction (requires min 2 monthly matches)', () async {
      final now = DateTime.now();
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: 'Spotify Premium',
          amount: 179.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 5)),
          isIncome: false,
          merchant: 'Spotify Premium',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(FakeTransactionRepository(transactions)),
          subscriptionRepositoryProvider.overrideWithValue(FakeSubscriptionRepository([])),
        ],
      );

      final detector = container.read(subscriptionDetectorServiceProvider);
      final candidates = await detector.detectSubscriptions();

      expect(candidates, isEmpty);
    });

    test('Rejects candidate with mismatched prices (above 5% price variance)', () async {
      final now = DateTime.now();
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: 'Amazon Prime',
          amount: 1499.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 5)),
          isIncome: false,
          merchant: 'Amazon Prime',
        ),
        TransactionModel.create(
          uid: 't2',
          title: 'Amazon Prime',
          amount: 899.0, // Significant price variance
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 35)),
          isIncome: false,
          merchant: 'Amazon Prime',
        ),
        TransactionModel.create(
          uid: 't3',
          title: 'Amazon Prime',
          amount: 1499.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 65)),
          isIncome: false,
          merchant: 'Amazon Prime',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(FakeTransactionRepository(transactions)),
          subscriptionRepositoryProvider.overrideWithValue(FakeSubscriptionRepository([])),
        ],
      );

      final detector = container.read(subscriptionDetectorServiceProvider);
      final candidates = await detector.detectSubscriptions();

      expect(candidates, isEmpty);
    });

    test('Key cleaning preserves leading digits (e.g. 7-Eleven)', () async {
      final now = DateTime.now();
      final transactions = [
        TransactionModel.create(
          uid: 't1',
          title: '7-Eleven Store',
          amount: 120.0,
          category: 'Shopping',
          date: now.subtract(const Duration(days: 5)),
          isIncome: false,
          merchant: '7-Eleven Store',
        ),
        TransactionModel.create(
          uid: 't2',
          title: '7-Eleven Store',
          amount: 120.0,
          category: 'Shopping',
          date: now.subtract(const Duration(days: 35)),
          isIncome: false,
          merchant: '7-Eleven Store',
        ),
        TransactionModel.create(
          uid: 't3',
          title: '7-Eleven Store',
          amount: 120.0,
          category: 'Shopping',
          date: now.subtract(const Duration(days: 65)),
          isIncome: false,
          merchant: '7-Eleven Store',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(FakeTransactionRepository(transactions)),
          subscriptionRepositoryProvider.overrideWithValue(FakeSubscriptionRepository([])),
        ],
      );

      final detector = container.read(subscriptionDetectorServiceProvider);
      final candidates = await detector.detectSubscriptions();

      expect(candidates, hasLength(1));
      expect(candidates.first.name, equals('7-eleven Store')); // Preserves '7-eleven' digit pattern!
    });

    test('Detects weekly micro-SaaS subscription (3 transactions, consistent ~7-day intervals, same price)', () async {
      final now = DateTime.now();
      
      final transactions = [
        TransactionModel.create(
          uid: 'w1',
          title: 'Canva Pro',
          amount: 199.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 2)),
          isIncome: false,
          merchant: 'Canva Pro',
        ),
        TransactionModel.create(
          uid: 'w2',
          title: 'Canva Pro',
          amount: 199.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 9)),
          isIncome: false,
          merchant: 'Canva Pro',
        ),
        TransactionModel.create(
          uid: 'w3',
          title: 'Canva Pro',
          amount: 199.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 16)),
          isIncome: false,
          merchant: 'Canva Pro',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(FakeTransactionRepository(transactions)),
          subscriptionRepositoryProvider.overrideWithValue(FakeSubscriptionRepository([])),
        ],
      );

      final detector = container.read(subscriptionDetectorServiceProvider);
      final candidates = await detector.detectSubscriptions();

      expect(candidates, hasLength(1));
      final cand = candidates.first;
      expect(cand.name, equals('Canva Pro'));
      expect(cand.amount, equals(199.0));
      expect(cand.billingCycle, equals('Weekly'));
      expect(cand.icon, equals('brush'));
    });

    test('Detects yearly cloud hosting subscription (2 transactions, consistent ~365-day interval, same price)', () async {
      final now = DateTime.now();
      
      final transactions = [
        TransactionModel.create(
          uid: 'y1',
          title: 'Microsoft 365',
          amount: 4899.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 10)),
          isIncome: false,
          merchant: 'Microsoft 365',
        ),
        TransactionModel.create(
          uid: 'y2',
          title: 'Microsoft 365',
          amount: 4899.0,
          category: 'Subscriptions',
          date: now.subtract(const Duration(days: 375)), // ~365 days difference
          isIncome: false,
          merchant: 'Microsoft 365',
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(FakeTransactionRepository(transactions)),
          subscriptionRepositoryProvider.overrideWithValue(FakeSubscriptionRepository([])),
        ],
      );

      final detector = container.read(subscriptionDetectorServiceProvider);
      final candidates = await detector.detectSubscriptions();

      expect(candidates, hasLength(1));
      final cand = candidates.first;
      expect(cand.name, equals('Microsoft 365'));
      expect(cand.amount, equals(4899.0));
      expect(cand.billingCycle, equals('Yearly'));
      expect(cand.icon, equals('computer'));
    });
  });
}

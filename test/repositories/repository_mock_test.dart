import 'package:flutter_test/flutter_test.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/budget_model.dart';
import 'package:vaultflow/shared/repositories/transaction_repository.dart';
import 'package:vaultflow/shared/repositories/budget_repository.dart';

void main() {
  group('Repository Mock Tests', () {
    late FakeTransactionRepository txnRepository;
    late FakeBudgetRepository budgetRepository;

    setUp(() {
      txnRepository = FakeTransactionRepository();
      budgetRepository = FakeBudgetRepository();
    });

    group('TransactionRepository Mock CRUD', () {
      test('add inserts transaction correctly', () async {
        final txn = TransactionModel.create(
          uid: 't-mock-1',
          title: 'Zomato Lunch',
          amount: 450.0,
          category: 'Food & Dining',
          date: DateTime.now(),
          isIncome: false,
        );

        final id = await txnRepository.add(txn);
        expect(id, isNotNull);

        final list = await txnRepository.getAll();
        expect(list.length, 1);
        expect(list.first.title, 'Zomato Lunch');
        expect(list.first.amount, 450.0);
      });

      test('delete removes transaction correctly', () async {
        final txn = TransactionModel.create(
          uid: 't-mock-2',
          title: 'Swiggy Dinner',
          amount: 600.0,
          category: 'Food & Dining',
          date: DateTime.now(),
          isIncome: false,
        )..id = 99; // Set explicit Isar mock ID

        await txnRepository.add(txn);
        var list = await txnRepository.getAll();
        expect(list.length, 1);

        await txnRepository.delete(99);
        list = await txnRepository.getAll();
        expect(list, isEmpty);
      });
    });

    group('BudgetRepository Mock CRUD', () {
      test('add and update limits work seamlessly', () async {
        final budget = BudgetModel.create(
          uid: 'b-mock-1',
          category: 'Shopping',
          limitAmount: 10000.0,
          spentAmount: 0.0,
          colorValue: 0xFFFF5722,
        )..id = 1;

        await budgetRepository.add(budget);
        var retrieved = await budgetRepository.getByCategory('Shopping');
        expect(retrieved, isNotNull);
        expect(retrieved!.limitAmount, 10000.0);

        budget.spentAmount = 3000.0;
        await budgetRepository.update(budget);

        retrieved = await budgetRepository.getByCategory('Shopping');
        expect(retrieved!.spentAmount, 3000.0);
        expect(retrieved.remaining, 7000.0);
      });
    });
  });
}

// ─── HARNESS FAKES FOR TESTING ISOLATION ────────────────────────────

class FakeTransactionRepository implements TransactionRepository {
  final List<TransactionModel> _store = [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<List<TransactionModel>> getAll() async {
    return _store;
  }

  @override
  Future<int> add(TransactionModel transaction) async {
    _store.add(transaction);
    return transaction.id;
  }

  @override
  Future<void> delete(int id) async {
    _store.removeWhere((t) => t.id == id);
  }

  @override
  Future<TransactionModel?> getByUid(String uid) async {
    final matches = _store.where((t) => t.uid == uid);
    return matches.isNotEmpty ? matches.first : null;
  }
}

class FakeBudgetRepository implements BudgetRepository {
  final List<BudgetModel> _store = [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<List<BudgetModel>> getAll() async {
    return _store;
  }

  @override
  Future<int> add(BudgetModel budget) async {
    _store.add(budget);
    return budget.id;
  }

  @override
  Future<void> update(BudgetModel budget) async {
    final idx = _store.indexWhere((b) => b.uid == budget.uid);
    if (idx != -1) {
      _store[idx] = budget;
    }
  }

  @override
  Future<BudgetModel?> getByCategory(String category) async {
    final matches = _store.where((b) => b.category.toLowerCase() == category.toLowerCase());
    return matches.isNotEmpty ? matches.first : null;
  }
}

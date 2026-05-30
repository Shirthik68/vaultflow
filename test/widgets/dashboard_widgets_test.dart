import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/features/dashboard/dashboard_screen.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  group('Dashboard Isolated Widgets Tests', () {
    testWidgets('PremiumBalanceCard renders mocked balances perfectly', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            balanceProvider.overrideWith((ref) => 54200.0),
            totalIncomeProvider.overrideWith((ref) => 90000.0),
            totalExpenseProvider.overrideWith((ref) => 35800.0),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: PremiumBalanceCard(),
            ),
          ),
        ),
      );

      // Verify that Net Balance label is shown
      expect(find.text('NET BALANCE'), findsOneWidget);

      // Verify that the Income and Spent labels exist
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Spent'), findsOneWidget);

      // Verify that mock amounts are formatted using compact notation (90000 -> 90.0K, 35800 -> 35.8K)
      expect(find.text('₹90.0K'), findsOneWidget);
      expect(find.text('₹35.8K'), findsOneWidget);

      // Settle any active tickers or animations
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('SpendingVelocityChart renders line chart accurately', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            weeklySpendingProvider.overrideWith((ref) => [1000.0, 1500.0, 800.0, 2000.0, 0.0, 500.0, 1200.0]),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SpendingVelocityChart(),
            ),
          ),
        ),
      );

      // Verify that the title is rendered
      expect(find.text('Weekly Velocity'), findsOneWidget);

      // Verify that LineChart is present
      expect(find.byType(LineChart), findsOneWidget);

      // Settle any active tickers or animations
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });

    testWidgets('RecentLedgerSection renders transactions list cleanly', (WidgetTester tester) async {
      final mockTxns = [
        TransactionModel.create(
          uid: 't-w1',
          title: 'Zomato Lunch',
          amount: 450.0,
          category: 'Food & Dining',
          date: DateTime.now(),
          isIncome: false,
        ),
        TransactionModel.create(
          uid: 't-w2',
          title: 'Salary Credit',
          amount: 80000.0,
          category: 'Income',
          date: DateTime.now(),
          isIncome: true,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            recentTransactionsProvider.overrideWith((ref) => mockTxns),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ListView(
                children: const [
                  RecentLedgerSection(),
                ],
              ),
            ),
          ),
        ),
      );

      // Verify that the section header exists
      expect(find.text('RECENT LEDGER'), findsOneWidget);

      // Verify both transaction cards are rendered
      expect(find.text('Zomato Lunch'), findsOneWidget);
      expect(find.text('Salary Credit'), findsOneWidget);

      // Verify amounts and signs are present (rendered using integer currency symbols)
      expect(find.text('-₹450'), findsOneWidget);
      expect(find.text('+₹80000'), findsOneWidget);

      // Settle the spring transition stagger delays and animations completely
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });
  });
}

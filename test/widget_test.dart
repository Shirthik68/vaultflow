import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/main.dart';
import 'package:vaultflow/shared/providers/finance_provider.dart';

void main() {
  testWidgets('VaultFlowApp builds smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame, overriding providers to avoid Isar db dependency
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          financeProvider.overrideWithValue(const FinanceState(
            transactions: [],
            budgets: [],
            subscriptions: [],
            savingsGoals: [],
            isLoading: false,
          )),
        ],
        child: const VaultFlowApp(dbInitialized: true, dbError: ""),
      ),
    );

    // Verify that our app builds
    expect(find.byType(VaultFlowApp), findsOneWidget);

    // Drain splash screen timers and settle onboarding screen animations
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}

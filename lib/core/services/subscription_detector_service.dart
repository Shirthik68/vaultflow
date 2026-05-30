import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/models/subscription_model.dart';
import 'package:vaultflow/shared/repositories/transaction_repository.dart';
import 'package:vaultflow/shared/repositories/subscription_repository.dart';
import 'package:vaultflow/shared/providers/subscription_provider.dart';

class DetectedSubscription {
  final String name;
  final double amount;
  final String billingCycle;
  final DateTime nextPaymentDate;
  final String icon;
  final String transactionCategory;
  final List<TransactionModel> historicalTransactions;

  DetectedSubscription({
    required this.name,
    required this.amount,
    required this.billingCycle,
    required this.nextPaymentDate,
    required this.icon,
    required this.transactionCategory,
    required this.historicalTransactions,
  });
}

class SubscriptionDetectorService {
  final Ref _ref;
  final _uuid = const Uuid();

  SubscriptionDetectorService(this._ref);

  /// Scan transaction history to auto-detect recurring subscription candidates
  Future<List<DetectedSubscription>> detectSubscriptions() async {
    final txns = await _ref.read(transactionRepositoryProvider).getAll();
    final activeSubs = await _ref.read(subscriptionRepositoryProvider).getAll();

    // Group transactions by lowercased merchant or cleaned title
    final Map<String, List<TransactionModel>> groups = {};
    for (final txn in txns) {
      if (txn.isIncome) continue;

      // Use merchant if available, otherwise sanitize title (e.g. "Netflix Inc" -> "netflix")
      String key = (txn.merchant != null && txn.merchant!.isNotEmpty)
          ? txn.merchant!.toLowerCase().trim()
          : txn.title.toLowerCase().trim();

      // Clean typical corporate suffixes but preserve leading digits/words
      key = key.replaceAll(RegExp(r'\b(?:inc|ltd|pvt|corp|limited|private)\b'), '').trim();
      key = key.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (key.length < 3) continue;

      groups.putIfAbsent(key, () => []).add(txn);
    }

    final List<DetectedSubscription> candidates = [];

    // Analyze groups
    groups.forEach((key, list) {
      if (list.length < 2) return;

      // Sort by date (descending)
      list.sort((a, b) => b.date.compareTo(a.date));

      // Check if it's already an active subscription
      final alreadySubscribed = activeSubs.any((s) => s.name.toLowerCase().contains(key) || key.contains(s.name.toLowerCase()));
      if (alreadySubscribed) return;

      // Analyze intervals
      int weeklyMatches = 0;
      int monthlyMatches = 0;
      int yearlyMatches = 0;
      double typicalAmount = list.first.amount;

      for (int i = 0; i < list.length - 1; i++) {
        final days = list[i].date.difference(list[i + 1].date).inDays;
        final amountDiff = (list[i].amount - list[i + 1].amount).abs();
        final amountDiffPct = amountDiff / list[i].amount;

        // Ensure price is consistent within 5% variance
        if (amountDiffPct < 0.05) {
          // Weekly: 6 to 9 days
          if (days >= 6 && days <= 9) {
            weeklyMatches++;
            typicalAmount = list[i].amount;
          }
          // Monthly: 25 to 35 days
          else if (days >= 25 && days <= 35) {
            monthlyMatches++;
            typicalAmount = list[i].amount;
          }
          // Yearly: 350 to 378 days
          else if (days >= 350 && days <= 378) {
            yearlyMatches++;
            typicalAmount = list[i].amount;
          }
        }
      }

      String? detectedCycle;
      int incrementDays = 30;

      // Classify recurring type
      if (weeklyMatches >= 2) {
        detectedCycle = 'Weekly';
        incrementDays = 7;
      } else if (monthlyMatches >= 2) {
        detectedCycle = 'Monthly';
        incrementDays = 30;
      } else if (yearlyMatches >= 1) { // 1 match is enough for yearly cycles
        detectedCycle = 'Yearly';
        incrementDays = 365;
      }

      if (detectedCycle != null) {
        // Find best match in service dictionary to give premium icon/metadata
        final serviceMetadata = _detectServiceMetadata(key);
        
        // Calculate next payment date based on last payment + interval increment
        final lastPaymentDate = list.first.date;
        DateTime nextPayment = lastPaymentDate.add(Duration(days: incrementDays));
        
        // If next payment would be in the past, roll it forward until in the future
        while (nextPayment.isBefore(DateTime.now())) {
          nextPayment = nextPayment.add(Duration(days: incrementDays));
        }

        candidates.add(
          DetectedSubscription(
            name: serviceMetadata['name'] ?? _capitalize(key),
            amount: typicalAmount,
            billingCycle: detectedCycle,
            nextPaymentDate: nextPayment,
            icon: serviceMetadata['icon'] ?? 'movie',
            transactionCategory: list.first.category,
            historicalTransactions: list,
          ),
        );
      }
    });

    return candidates;
  }

  /// Converts a detected subscription candidate into an active subscription record
  Future<void> approveSubscription(DetectedSubscription candidate) async {
    await _ref.read(subscriptionNotifierProvider.notifier).addSubscription(
      name: candidate.name,
      amount: candidate.amount,
      billingCycle: candidate.billingCycle,
      nextPayment: candidate.nextPaymentDate,
      icon: candidate.icon,
      detectedFrom: 'auto-detected',
    );
  }

  Map<String, String> _detectServiceMetadata(String key) {
    final dict = {
      'netflix': {'name': 'Netflix', 'icon': 'movie'},
      'spotify': {'name': 'Spotify', 'icon': 'music_note'},
      'youtube': {'name': 'YouTube Premium', 'icon': 'play_circle_filled'},
      'yt premium': {'name': 'YouTube Premium', 'icon': 'play_circle_filled'},
      'prime': {'name': 'Amazon Prime', 'icon': 'shopping_basket'},
      'amazonprime': {'name': 'Amazon Prime', 'icon': 'shopping_basket'},
      'hotstar': {'name': 'Disney+ Hotstar', 'icon': 'movie'},
      'disney': {'name': 'Disney+ Hotstar', 'icon': 'movie'},
      'icloud': {'name': 'iCloud Storage', 'icon': 'cloud'},
      'apple': {'name': 'Apple One', 'icon': 'phonelink'},
      'google': {'name': 'Google One', 'icon': 'cloud'},
      'gsuite': {'name': 'Google One', 'icon': 'cloud'},
      'microsoft': {'name': 'Microsoft 365', 'icon': 'computer'},
      'office365': {'name': 'Microsoft 365', 'icon': 'computer'},
      'canva': {'name': 'Canva Pro', 'icon': 'brush'},
      'adobe': {'name': 'Adobe Creative Cloud', 'icon': 'brush'},
      'figma': {'name': 'Figma Professional', 'icon': 'web'},
      'github': {'name': 'GitHub Copilot', 'icon': 'code'},
      'chatgpt': {'name': 'ChatGPT Plus', 'icon': 'bolt'},
      'openai': {'name': 'ChatGPT Plus', 'icon': 'bolt'},
      'midjourney': {'name': 'Midjourney AI', 'icon': 'palette'},
      'zoom': {'name': 'Zoom Pro', 'icon': 'videocam'},
      'swiggyone': {'name': 'Swiggy One', 'icon': 'restaurant'},
      'zomatogold': {'name': 'Zomato Gold', 'icon': 'restaurant'},
    };

    for (final entry in dict.entries) {
      if (key.contains(entry.key)) {
        return entry.value;
      }
    }
    return {};
  }

  String _capitalize(String s) {
    if (s.isEmpty) return "";
    return s.split(' ').map((word) {
      if (word.isEmpty) return "";
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }
}

final subscriptionDetectorServiceProvider = Provider<SubscriptionDetectorService>((ref) {
  return SubscriptionDetectorService(ref);
});

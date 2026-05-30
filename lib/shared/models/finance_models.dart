import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;
  final String icon;
  final List<String> tags;
  final bool isRecurring;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
    required this.icon,
    this.tags = const [],
    this.isRecurring = false,
  });

  Transaction copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    bool? isIncome,
    String? icon,
    List<String>? tags,
    bool? isRecurring,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      isIncome: isIncome ?? this.isIncome,
      icon: icon ?? this.icon,
      tags: tags ?? this.tags,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }
}

class Budget {
  final String category;
  final double limit;
  final double spent;
  final Color color;
  final String aiRecommendation;

  Budget({
    required this.category,
    required this.limit,
    required this.spent,
    required this.color,
    required this.aiRecommendation,
  });

  double get progress => (spent / limit).clamp(0.0, 1.0);
  bool get isOverBudget => spent > limit;
  bool get isNearLimit => spent >= (limit * 0.85);

  Budget copyWith({
    String? category,
    double? limit,
    double? spent,
    Color? color,
    String? aiRecommendation,
  }) {
    return Budget(
      category: category ?? this.category,
      limit: limit ?? this.limit,
      spent: spent ?? this.spent,
      color: color ?? this.color,
      aiRecommendation: aiRecommendation ?? this.aiRecommendation,
    );
  }
}

class Subscription {
  final String id;
  final String name;
  final double amount;
  final String billingCycle; // e.g. "Monthly", "Yearly"
  final DateTime nextPayment;
  final String icon;
  final bool unusedAlert;

  Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.billingCycle,
    required this.nextPayment,
    required this.icon,
    this.unusedAlert = false,
  });

  Subscription copyWith({
    String? id,
    String? name,
    double? amount,
    String? billingCycle,
    DateTime? nextPayment,
    String? icon,
    bool? unusedAlert,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      billingCycle: billingCycle ?? this.billingCycle,
      nextPayment: nextPayment ?? this.nextPayment,
      icon: icon ?? this.icon,
      unusedAlert: unusedAlert ?? this.unusedAlert,
    );
  }
}

class SavingsGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final String category;
  final DateTime deadline;

  SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.category,
    required this.deadline,
  });

  double get progress => (currentAmount / targetAmount).clamp(0.0, 1.0);
  int get daysLeft => deadline.difference(DateTime.now()).inDays;

  SavingsGoal copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? category,
    DateTime? deadline,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      category: category ?? this.category,
      deadline: deadline ?? this.deadline,
    );
  }
}

class AIInsight {
  final String id;
  final String title;
  final String message;
  final String severity; // "low", "medium", "high"
  final String category;
  final String actionLabel;

  AIInsight({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    required this.category,
    required this.actionLabel,
  });
}

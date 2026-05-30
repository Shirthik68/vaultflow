import 'package:isar/isar.dart';

part 'savings_goal_model.g.dart';

@collection
class SavingsGoalModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;

  late String name;
  late double targetAmount;
  late double currentAmount;
  late String category;
  late DateTime deadline;
  late bool isCompleted;

  // Contribution tracking
  late List<double> contributionHistory;
  late List<DateTime> contributionDates;

  late DateTime createdAt;
  late DateTime updatedAt;

  SavingsGoalModel();

  factory SavingsGoalModel.create({
    required String uid,
    required String name,
    required double targetAmount,
    double currentAmount = 0.0,
    required String category,
    required DateTime deadline,
  }) {
    final now = DateTime.now();
    return SavingsGoalModel()
      ..uid = uid
      ..name = name
      ..targetAmount = targetAmount
      ..currentAmount = currentAmount
      ..category = category
      ..deadline = deadline
      ..isCompleted = false
      ..contributionHistory = []
      ..contributionDates = []
      ..createdAt = now
      ..updatedAt = now;
  }

  double get progress => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;
  int get daysLeft => deadline.difference(DateTime.now()).inDays;
  double get remaining => (targetAmount - currentAmount).clamp(0.0, double.infinity);
  bool get isExpired => deadline.isBefore(DateTime.now()) && !isCompleted;

  double get requiredDailyContribution {
    if (daysLeft <= 0) return remaining;
    return remaining / daysLeft;
  }

  double get requiredMonthlyContribution {
    final monthsLeft = daysLeft / 30;
    if (monthsLeft <= 0) return remaining;
    return remaining / monthsLeft;
  }

  bool get isMilestone25 => progress >= 0.25 && progress < 0.50;
  bool get isMilestone50 => progress >= 0.50 && progress < 0.75;
  bool get isMilestone75 => progress >= 0.75 && progress < 1.0;
  bool get isMilestone100 => progress >= 1.0;
}

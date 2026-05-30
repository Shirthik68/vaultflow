import 'package:isar/isar.dart';

part 'budget_model.g.dart';

@collection
class BudgetModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;

  @Index(unique: true)
  late String category;

  late double limitAmount;
  late double spentAmount;
  late int colorValue; // Store Color as int since Color isn't serializable

  String? aiRecommendation;

  @Index()
  late int month; // 1-12
  late int year;

  late DateTime createdAt;
  late DateTime updatedAt;

  BudgetModel();

  factory BudgetModel.create({
    required String uid,
    required String category,
    required double limitAmount,
    double spentAmount = 0.0,
    required int colorValue,
    String? aiRecommendation,
    int? month,
    int? year,
  }) {
    final now = DateTime.now();
    return BudgetModel()
      ..uid = uid
      ..category = category
      ..limitAmount = limitAmount
      ..spentAmount = spentAmount
      ..colorValue = colorValue
      ..aiRecommendation = aiRecommendation
      ..month = month ?? now.month
      ..year = year ?? now.year
      ..createdAt = now
      ..updatedAt = now;
  }

  double get progress => limitAmount > 0 ? (spentAmount / limitAmount).clamp(0.0, 1.5) : 0.0;
  bool get isOverBudget => spentAmount > limitAmount;
  bool get isNearLimit => spentAmount >= (limitAmount * 0.85);
  double get remaining => (limitAmount - spentAmount).clamp(0.0, double.infinity);
  double get overageAmount => isOverBudget ? spentAmount - limitAmount : 0.0;
}

import 'package:isar/isar.dart';

part 'subscription_model.g.dart';

@collection
class SubscriptionModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;

  late String name;
  late double amount;

  @Index()
  late String billingCycle; // 'Monthly', 'Quarterly', 'Yearly'

  late DateTime nextPayment;
  late String icon;
  late bool unusedAlert;
  late bool isActive;

  String? category;
  String? detectedFrom; // 'manual', 'sms', 'notification', 'auto-detected'
  DateTime? lastPaymentDate;
  int? missedPayments;

  late DateTime createdAt;
  late DateTime updatedAt;

  SubscriptionModel();

  factory SubscriptionModel.create({
    required String uid,
    required String name,
    required double amount,
    required String billingCycle,
    required DateTime nextPayment,
    String icon = 'subscriptions',
    bool unusedAlert = false,
    bool isActive = true,
    String? category,
    String detectedFrom = 'manual',
    DateTime? lastPaymentDate,
  }) {
    final now = DateTime.now();
    return SubscriptionModel()
      ..uid = uid
      ..name = name
      ..amount = amount
      ..billingCycle = billingCycle
      ..nextPayment = nextPayment
      ..icon = icon
      ..unusedAlert = unusedAlert
      ..isActive = isActive
      ..category = category
      ..detectedFrom = detectedFrom
      ..lastPaymentDate = lastPaymentDate
      ..missedPayments = 0
      ..createdAt = now
      ..updatedAt = now;
  }

  int get daysUntilNextPayment => nextPayment.difference(DateTime.now()).inDays;
  bool get isDueSoon => daysUntilNextPayment <= 3 && daysUntilNextPayment >= 0;
  bool get isOverdue => nextPayment.isBefore(DateTime.now());

  double get yearlyAmount {
    switch (billingCycle.toLowerCase()) {
      case 'monthly':
        return amount * 12;
      case 'quarterly':
        return amount * 4;
      case 'yearly':
        return amount;
      default:
        return amount * 12;
    }
  }
}

import 'package:isar/isar.dart';

part 'transaction_model.g.dart';

@collection
class TransactionModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String uid;

  late String title;
  late double amount;

  @Index()
  late String category;

  @Index()
  late DateTime date;

  late bool isIncome;
  late String icon;
  late List<String> tags;
  late bool isRecurring;

  String? merchant;
  String? accountNumber;
  String? upiId;
  String? bankName;

  @Index()
  String? source; // 'manual', 'sms', 'notification', 'ocr'

  String? note;
  String? ocrScanId;

  @Index()
  late DateTime createdAt;
  late DateTime updatedAt;

  // Recurring transaction fields
  String? recurringFrequency; // 'daily', 'weekly', 'monthly', 'yearly'
  DateTime? nextRecurringDate;

  TransactionModel();

  factory TransactionModel.create({
    required String uid,
    required String title,
    required double amount,
    required String category,
    required DateTime date,
    required bool isIncome,
    String icon = 'wallet',
    List<String> tags = const [],
    bool isRecurring = false,
    String? merchant,
    String? accountNumber,
    String? upiId,
    String? bankName,
    String source = 'manual',
    String? note,
    String? ocrScanId,
    String? recurringFrequency,
    DateTime? nextRecurringDate,
  }) {
    final model = TransactionModel()
      ..uid = uid
      ..title = title
      ..amount = amount
      ..category = category
      ..date = date
      ..isIncome = isIncome
      ..icon = icon
      ..tags = tags
      ..isRecurring = isRecurring
      ..merchant = merchant
      ..accountNumber = accountNumber
      ..upiId = upiId
      ..bankName = bankName
      ..source = source
      ..note = note
      ..ocrScanId = ocrScanId
      ..recurringFrequency = recurringFrequency
      ..nextRecurringDate = nextRecurringDate
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();
    return model;
  }

  TransactionModel copyWithUpdates({
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    bool? isIncome,
    String? icon,
    List<String>? tags,
    bool? isRecurring,
    String? merchant,
    String? note,
    String? recurringFrequency,
    DateTime? nextRecurringDate,
  }) {
    if (title != null) this.title = title;
    if (amount != null) this.amount = amount;
    if (category != null) this.category = category;
    if (date != null) this.date = date;
    if (isIncome != null) this.isIncome = isIncome;
    if (icon != null) this.icon = icon;
    if (tags != null) this.tags = tags;
    if (isRecurring != null) this.isRecurring = isRecurring;
    if (merchant != null) this.merchant = merchant;
    if (note != null) this.note = note;
    if (recurringFrequency != null) this.recurringFrequency = recurringFrequency;
    if (nextRecurringDate != null) this.nextRecurringDate = nextRecurringDate;
    updatedAt = DateTime.now();
    return this;
  }
}

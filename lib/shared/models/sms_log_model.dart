import 'package:isar/isar.dart';

part 'sms_log_model.g.dart';

@collection
class SmsLogModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String sender;

  late String body;

  @Index()
  late DateTime timestamp;

  double? parsedAmount;
  String? parsedCategory;
  late bool isParsedSuccessfully;

  SmsLogModel();

  factory SmsLogModel.create({
    required String sender,
    required String body,
    required DateTime timestamp,
    double? parsedAmount,
    String? parsedCategory,
    required bool isParsedSuccessfully,
  }) {
    return SmsLogModel()
      ..sender = sender
      ..body = body
      ..timestamp = timestamp
      ..parsedAmount = parsedAmount
      ..parsedCategory = parsedCategory
      ..isParsedSuccessfully = isParsedSuccessfully;
  }
}

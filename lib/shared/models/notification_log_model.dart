import 'package:isar/isar.dart';

part 'notification_log_model.g.dart';

@collection
class NotificationLogModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String appName;

  late String title;
  late String body;

  @Index()
  late DateTime timestamp;

  double? parsedAmount;
  String? parsedCategory;
  late bool isParsedSuccessfully;

  NotificationLogModel();

  factory NotificationLogModel.create({
    required String appName,
    required String title,
    required String body,
    required DateTime timestamp,
    double? parsedAmount,
    String? parsedCategory,
    required bool isParsedSuccessfully,
  }) {
    return NotificationLogModel()
      ..appName = appName
      ..title = title
      ..body = body
      ..timestamp = timestamp
      ..parsedAmount = parsedAmount
      ..parsedCategory = parsedCategory
      ..isParsedSuccessfully = isParsedSuccessfully;
  }
}

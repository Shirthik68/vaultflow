import 'package:isar/isar.dart';

part 'insight_model.g.dart';

@collection
class InsightModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;

  late String title;
  late String message;

  @Index()
  late String severity; // 'low', 'medium', 'high'

  late String category;
  late String actionLabel;
  String? actionRoute; // Navigation route for the action button

  late bool isDismissed;
  late bool isActioned;

  late DateTime generatedAt;
  DateTime? dismissedAt;

  InsightModel();

  factory InsightModel.create({
    required String uid,
    required String title,
    required String message,
    required String severity,
    required String category,
    required String actionLabel,
    String? actionRoute,
  }) {
    return InsightModel()
      ..uid = uid
      ..title = title
      ..message = message
      ..severity = severity
      ..category = category
      ..actionLabel = actionLabel
      ..actionRoute = actionRoute
      ..isDismissed = false
      ..isActioned = false
      ..generatedAt = DateTime.now();
  }
}

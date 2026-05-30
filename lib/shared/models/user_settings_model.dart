import 'package:isar/isar.dart';

part 'user_settings_model.g.dart';

@collection
class UserSettingsModel {
  Id id = 0; // Singleton — only one settings record

  late String userName;
  late bool isDarkTheme;
  late bool faceIdEnabled;
  late bool isFirstLaunch;
  late bool onboardingCompleted;

  // Permission states (persisted so we remember across restarts)
  late bool smsPermissionGranted;
  late bool notificationPermissionGranted;
  late bool cameraPermissionGranted;
  late bool storagePermissionGranted;
  late bool notificationListenerEnabled;

  // Notification preferences
  late bool budgetAlerts;
  late bool subscriptionReminders;
  late bool savingsMilestones;
  late bool transactionAlerts;

  // Privacy
  late bool hideBalances;
  late bool biometricLock;

  // App metadata
  String? lastBackupDate;
  late int appOpenCount;

  late DateTime createdAt;
  late DateTime updatedAt;

  UserSettingsModel();

  factory UserSettingsModel.defaults() {
    final now = DateTime.now();
    return UserSettingsModel()
      ..userName = ''
      ..isDarkTheme = true
      ..faceIdEnabled = false
      ..isFirstLaunch = true
      ..onboardingCompleted = false
      ..smsPermissionGranted = false
      ..notificationPermissionGranted = false
      ..cameraPermissionGranted = false
      ..storagePermissionGranted = false
      ..notificationListenerEnabled = false
      ..budgetAlerts = true
      ..subscriptionReminders = true
      ..savingsMilestones = true
      ..transactionAlerts = true
      ..hideBalances = false
      ..biometricLock = false
      ..appOpenCount = 0
      ..createdAt = now
      ..updatedAt = now;
  }
}

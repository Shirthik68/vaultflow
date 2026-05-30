import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/user_settings_model.dart';
import 'package:vaultflow/shared/repositories/settings_repository.dart';

class SettingsNotifier extends AutoDisposeAsyncNotifier<UserSettingsModel> {
  @override
  Future<UserSettingsModel> build() async {
    final repo = ref.watch(settingsRepositoryProvider);
    return repo.getSettings();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }

  Future<void> setUserName(String name) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setUserName(name);
    ref.invalidateSelf();
  }

  Future<void> setDarkTheme(bool value) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setDarkTheme(value);
    ref.invalidateSelf();
  }

  Future<void> toggleFaceId(bool value) async {
    final repo = ref.read(settingsRepositoryProvider);
    final settings = await repo.getSettings();
    settings.faceIdEnabled = value;
    await repo.updateSettings(settings);
    ref.invalidateSelf();
  }

  Future<void> completeOnboarding() async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.completeOnboarding();
    await repo.completeFirstLaunch();
    ref.invalidateSelf();
  }

  Future<void> updatePermissions({
    bool? sms,
    bool? notification,
    bool? camera,
    bool? storage,
    bool? notificationListener,
  }) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setPermissionState(
      sms: sms,
      notification: notification,
      camera: camera,
      storage: storage,
      notificationListener: notificationListener,
    );
    ref.invalidateSelf();
  }

  Future<void> setNotificationPreferences({
    bool? budgetAlerts,
    bool? subscriptionReminders,
    bool? savingsMilestones,
    bool? transactionAlerts,
  }) async {
    final repo = ref.read(settingsRepositoryProvider);
    final settings = await repo.getSettings();
    if (budgetAlerts != null) settings.budgetAlerts = budgetAlerts;
    if (subscriptionReminders != null) settings.subscriptionReminders = subscriptionReminders;
    if (savingsMilestones != null) settings.savingsMilestones = savingsMilestones;
    if (transactionAlerts != null) settings.transactionAlerts = transactionAlerts;
    await repo.updateSettings(settings);
    ref.invalidateSelf();
  }

  Future<void> toggleHideBalances(bool value) async {
    final repo = ref.read(settingsRepositoryProvider);
    final settings = await repo.getSettings();
    settings.hideBalances = value;
    await repo.updateSettings(settings);
    ref.invalidateSelf();
  }

  Future<void> toggleBiometricLock(bool value) async {
    final repo = ref.read(settingsRepositoryProvider);
    final settings = await repo.getSettings();
    settings.biometricLock = value;
    await repo.updateSettings(settings);
    ref.invalidateSelf();
  }
}

final settingsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<SettingsNotifier, UserSettingsModel>(
  SettingsNotifier.new,
);

// Convenience derived providers
final userNameProvider = AutoDisposeFutureProvider<String>((ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.getUserName();
});

final isFirstLaunchProvider = AutoDisposeFutureProvider<bool>((ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.isFirstLaunch();
});

final isOnboardingCompletedProvider = AutoDisposeFutureProvider<bool>((ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.isOnboardingCompleted();
});

final isDarkThemeProvider = AutoDisposeFutureProvider<bool>((ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.isDarkTheme();
});

// Greeting provider - generates dynamic greeting with user name
final greetingProvider = AutoDisposeFutureProvider<String>((ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  final userName = await repo.getUserName();
  final hour = DateTime.now().hour;

  String greeting;
  if (hour < 5) {
    greeting = 'Good Night';
  } else if (hour < 12) {
    greeting = 'Good Morning';
  } else if (hour < 17) {
    greeting = 'Good Afternoon';
  } else if (hour < 21) {
    greeting = 'Good Evening';
  } else {
    greeting = 'Good Night';
  }

  if (userName.isEmpty) return greeting;
  return '$greeting, $userName';
});

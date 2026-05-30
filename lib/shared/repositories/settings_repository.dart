import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/shared/models/user_settings_model.dart';
import 'package:vaultflow/core/database/isar_database.dart';

class SettingsRepository {
  final Isar _isar;

  SettingsRepository(this._isar);

  Future<UserSettingsModel> getSettings() async {
    final settings = await _isar.userSettingsModels.get(0);
    if (settings == null) {
      final defaults = UserSettingsModel.defaults();
      await _isar.writeTxn(() async {
        await _isar.userSettingsModels.put(defaults);
      });
      return defaults;
    }
    return settings;
  }

  Future<void> updateSettings(UserSettingsModel settings) async {
    settings.updatedAt = DateTime.now();
    await _isar.writeTxn(() async {
      await _isar.userSettingsModels.put(settings);
    });
  }

  // ── Convenience getters/setters ──

  Future<String> getUserName() async {
    final settings = await getSettings();
    return settings.userName;
  }

  Future<void> setUserName(String name) async {
    final settings = await getSettings();
    settings.userName = name;
    await updateSettings(settings);
  }

  Future<bool> isFirstLaunch() async {
    final settings = await getSettings();
    return settings.isFirstLaunch;
  }

  Future<void> completeFirstLaunch() async {
    final settings = await getSettings();
    settings.isFirstLaunch = false;
    await updateSettings(settings);
  }

  Future<void> completeOnboarding() async {
    final settings = await getSettings();
    settings.onboardingCompleted = true;
    await updateSettings(settings);
  }

  Future<bool> isOnboardingCompleted() async {
    final settings = await getSettings();
    return settings.onboardingCompleted;
  }

  Future<bool> isDarkTheme() async {
    final settings = await getSettings();
    return settings.isDarkTheme;
  }

  Future<void> setDarkTheme(bool value) async {
    final settings = await getSettings();
    settings.isDarkTheme = value;
    await updateSettings(settings);
  }

  Future<void> incrementAppOpen() async {
    final settings = await getSettings();
    settings.appOpenCount++;
    await updateSettings(settings);
  }

  Future<void> setPermissionState({
    bool? sms,
    bool? notification,
    bool? camera,
    bool? storage,
    bool? notificationListener,
  }) async {
    final settings = await getSettings();
    if (sms != null) settings.smsPermissionGranted = sms;
    if (notification != null) settings.notificationPermissionGranted = notification;
    if (camera != null) settings.cameraPermissionGranted = camera;
    if (storage != null) settings.storagePermissionGranted = storage;
    if (notificationListener != null) settings.notificationListenerEnabled = notificationListener;
    await updateSettings(settings);
  }

  Stream<void> watchSettings() {
    return _isar.userSettingsModels.watchLazy();
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return SettingsRepository(isar);
});

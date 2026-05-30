import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vaultflow/shared/providers/settings_provider.dart';

class PermissionState {
  final bool hasSmsPermission;
  final bool hasNotificationPermission;
  final bool hasCameraPermission;
  final bool hasStoragePermission;
  final bool hasNotificationListenerPermission;

  const PermissionState({
    this.hasSmsPermission = false,
    this.hasNotificationPermission = false,
    this.hasCameraPermission = false,
    this.hasStoragePermission = false,
    this.hasNotificationListenerPermission = false,
  });

  PermissionState copyWith({
    bool? hasSmsPermission,
    bool? hasNotificationPermission,
    bool? hasCameraPermission,
    bool? hasStoragePermission,
    bool? hasNotificationListenerPermission,
  }) {
    return PermissionState(
      hasSmsPermission: hasSmsPermission ?? this.hasSmsPermission,
      hasNotificationPermission: hasNotificationPermission ?? this.hasNotificationPermission,
      hasCameraPermission: hasCameraPermission ?? this.hasCameraPermission,
      hasStoragePermission: hasStoragePermission ?? this.hasStoragePermission,
      hasNotificationListenerPermission: hasNotificationListenerPermission ?? this.hasNotificationListenerPermission,
    );
  }
}

class PermissionNotifier extends StateNotifier<PermissionState> {
  final Ref _ref;

  PermissionNotifier(this._ref) : super(const PermissionState()) {
    _loadPersistedPermissions();
  }

  Future<void> _loadPersistedPermissions() async {
    try {
      final settings = await _ref.read(settingsNotifierProvider.future);
      state = PermissionState(
        hasSmsPermission: settings.smsPermissionGranted,
        hasNotificationPermission: settings.notificationPermissionGranted,
        hasCameraPermission: settings.cameraPermissionGranted,
        hasStoragePermission: settings.storagePermissionGranted,
        hasNotificationListenerPermission: settings.notificationListenerEnabled,
      );
    } catch (_) {
      // Settings not yet loaded — use defaults
    }
  }

  Future<bool> requestSmsPermission() async {
    final status = await Permission.sms.request();
    final granted = status.isGranted;
    state = state.copyWith(hasSmsPermission: granted);
    _ref.read(settingsNotifierProvider.notifier).updatePermissions(sms: granted);

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return granted;
  }

  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    final granted = status.isGranted;
    state = state.copyWith(hasNotificationPermission: granted);
    _ref.read(settingsNotifierProvider.notifier).updatePermissions(notification: granted);

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return granted;
  }

  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    final granted = status.isGranted;
    state = state.copyWith(hasCameraPermission: granted);
    _ref.read(settingsNotifierProvider.notifier).updatePermissions(camera: granted);

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return granted;
  }

  Future<bool> requestStoragePermission() async {
    // On Android 13+ (API 33), use Permission.photos instead of storage
    PermissionStatus status;
    try {
      status = await Permission.photos.request();
    } catch (_) {
      // Fallback to storage for older Android versions
      status = await Permission.storage.request();
    }
    final granted = status.isGranted;
    state = state.copyWith(hasStoragePermission: granted);
    _ref.read(settingsNotifierProvider.notifier).updatePermissions(storage: granted);

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return granted;
  }

  Future<void> toggleSmsPermission() async {
    if (state.hasSmsPermission) {
      state = state.copyWith(hasSmsPermission: false);
      _ref.read(settingsNotifierProvider.notifier).updatePermissions(sms: false);
    } else {
      await requestSmsPermission();
    }
  }

  Future<void> toggleNotificationPermission() async {
    if (state.hasNotificationPermission) {
      state = state.copyWith(hasNotificationPermission: false);
      _ref.read(settingsNotifierProvider.notifier).updatePermissions(notification: false);
    } else {
      await requestNotificationPermission();
    }
  }

  Future<void> toggleCameraPermission() async {
    if (state.hasCameraPermission) {
      state = state.copyWith(hasCameraPermission: false);
      _ref.read(settingsNotifierProvider.notifier).updatePermissions(camera: false);
    } else {
      await requestCameraPermission();
    }
  }

  Future<void> toggleStoragePermission() async {
    if (state.hasStoragePermission) {
      state = state.copyWith(hasStoragePermission: false);
      _ref.read(settingsNotifierProvider.notifier).updatePermissions(storage: false);
    } else {
      await requestStoragePermission();
    }
  }

  void setNotificationListenerEnabled(bool value) {
    state = state.copyWith(hasNotificationListenerPermission: value);
    _ref.read(settingsNotifierProvider.notifier).updatePermissions(notificationListener: value);
  }

  Future<void> checkAllPermissions() async {
    final sms = await Permission.sms.isGranted;
    final notification = await Permission.notification.isGranted;
    final camera = await Permission.camera.isGranted;
    
    // Check both photos (Android 13+) and storage (older)
    bool storage = false;
    try {
      storage = await Permission.photos.isGranted;
    } catch (_) {
      storage = await Permission.storage.isGranted;
    }

    state = PermissionState(
      hasSmsPermission: sms,
      hasNotificationPermission: notification,
      hasCameraPermission: camera,
      hasStoragePermission: storage,
      hasNotificationListenerPermission: state.hasNotificationListenerPermission,
    );
  }
}

final permissionProvider =
    StateNotifierProvider<PermissionNotifier, PermissionState>((ref) {
  return PermissionNotifier(ref);
});

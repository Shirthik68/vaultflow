import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/services/developer_log_service.dart';
import 'package:vaultflow/core/services/notification_service.dart';
import 'package:vaultflow/core/services/permission_service.dart';
import 'package:vaultflow/core/services/sms_parser_service.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';

class AutonomousTrackerService {
  final Ref _ref;
  bool _smsListenerActive = false;
  bool _notificationListenerActive = false;

  AutonomousTrackerService(this._ref);

  void syncTrackingInterceptors(PermissionState permissions) {
    if (!Platform.isAndroid) return;

    // 1. Foreground SMS Interceptor
    if (permissions.hasSmsPermission && !_smsListenerActive) {
      try {
        _ref.read(developerLogProvider.notifier).log('SYSTEM', 'Activating on-device foreground SMS transaction listener...');
        _ref.read(smsParserServiceProvider).listenForSms((parsed) async {
          final success = await _ref.read(transactionNotifierProvider.notifier).addFromParsedSource(
            amount: parsed.amount,
            merchant: parsed.merchant,
            category: parsed.category,
            isIncome: parsed.isIncome,
            source: 'sms',
            bankName: parsed.bankName,
            upiId: parsed.upiId,
            tags: parsed.tags,
            date: parsed.date,
          );
          if (success) {
            _ref.read(developerLogProvider.notifier).log(
              'SYSTEM',
              'Foreground SMS Intercepted & Logged: ₹${parsed.amount} spent at ${parsed.merchant}'
            );
          }
        });
        _smsListenerActive = true;
      } catch (e) {
        _ref.read(developerLogProvider.notifier).log('SYSTEM', 'Failed to register foreground SMS listener: $e');
      }
    }

    // 2. Push Notification Interceptor
    if (permissions.hasNotificationPermission && !_notificationListenerActive) {
      try {
        _ref.read(developerLogProvider.notifier).log('SYSTEM', 'Activating on-device background/foreground notification listener...');
        _ref.read(notificationParserServiceProvider).setNotificationHandler((data) async {
          final title = data['title'] as String? ?? '';
          final body = data['body'] as String? ?? '';
          final pkg = data['packageName'] as String? ?? '';

          final parsed = _ref.read(notificationParserServiceProvider).parseNotification(title, body, pkg);
          if (parsed != null) {
            final success = await _ref.read(transactionNotifierProvider.notifier).addFromParsedSource(
              amount: parsed.amount,
              merchant: parsed.merchant,
              category: parsed.category,
              isIncome: parsed.isIncome,
              source: 'notification',
              tags: parsed.tags,
              date: parsed.date,
            );
            if (success) {
              _ref.read(developerLogProvider.notifier).log(
                'SYSTEM',
                'Push Notification Intercepted & Logged: ₹${parsed.amount} from ${parsed.merchant}'
              );
            }
          }
        });
        _notificationListenerActive = true;
      } catch (e) {
        _ref.read(developerLogProvider.notifier).log('SYSTEM', 'Failed to register notification listener: $e');
      }
    }
  }
}

final autonomousTrackerServiceProvider = Provider<AutonomousTrackerService>((ref) {
  final tracker = AutonomousTrackerService(ref);
  
  // Reactively sync listeners whenever permissions change
  ref.listen<PermissionState>(permissionProvider, (previous, next) {
    tracker.syncTrackingInterceptors(next);
  }, fireImmediately: true);

  return tracker;
});

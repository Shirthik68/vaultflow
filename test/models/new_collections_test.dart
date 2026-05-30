import 'package:flutter_test/flutter_test.dart';
import 'package:vaultflow/shared/models/user_profile_model.dart';
import 'package:vaultflow/shared/models/notification_log_model.dart';
import 'package:vaultflow/shared/models/sms_log_model.dart';

void main() {
  group('New Isar Collections Tests', () {
    group('UserProfileModel Tests', () {
      test('create factory binds fields correctly and assigns current time', () {
        final profile = UserProfileModel.create(
          uid: 'user-vip-789',
          displayName: 'Sundar Shirthik',
          email: 'sundar@vaultflow.ai',
          avatarUrl: 'https://vaultflow.ai/avatar.png',
          premiumTier: 'Quantum VIP',
          monthlyBudgetLimit: 90000.0,
        );

        expect(profile.id, 0); // Singleton default ID
        expect(profile.uid, 'user-vip-789');
        expect(profile.displayName, 'Sundar Shirthik');
        expect(profile.email, 'sundar@vaultflow.ai');
        expect(profile.avatarUrl, 'https://vaultflow.ai/avatar.png');
        expect(profile.premiumTier, 'Quantum VIP');
        expect(profile.monthlyBudgetLimit, 90000.0);
        expect(profile.createdAt, isNotNull);
        expect(profile.updatedAt, isNotNull);
      });
    });

    group('NotificationLogModel Tests', () {
      test('create factory binds parameters correctly', () {
        final now = DateTime.now();
        final log = NotificationLogModel.create(
          appName: 'Google Pay',
          title: 'Paid Swiggy',
          body: 'Debited INR 540.0 for Food',
          timestamp: now,
          parsedAmount: 540.0,
          parsedCategory: 'Food',
          isParsedSuccessfully: true,
        );

        expect(log.appName, 'Google Pay');
        expect(log.title, 'Paid Swiggy');
        expect(log.body, 'Debited INR 540.0 for Food');
        expect(log.timestamp, now);
        expect(log.parsedAmount, 540.0);
        expect(log.parsedCategory, 'Food');
        expect(log.isParsedSuccessfully, isTrue);
      });
    });

    group('SmsLogModel Tests', () {
      test('create factory binds parameters correctly', () {
        final now = DateTime.now();
        final log = SmsLogModel.create(
          sender: 'HDFC',
          body: 'Dear Swiggy, your account has been debited with INR 2500.00',
          timestamp: now,
          parsedAmount: 2500.00,
          parsedCategory: 'Shopping',
          isParsedSuccessfully: true,
        );

        expect(log.sender, 'HDFC');
        expect(log.body, 'Dear Swiggy, your account has been debited with INR 2500.00');
        expect(log.timestamp, now);
        expect(log.parsedAmount, 2500.00);
        expect(log.parsedCategory, 'Shopping');
        expect(log.isParsedSuccessfully, isTrue);
      });
    });
  });
}

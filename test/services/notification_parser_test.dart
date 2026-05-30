import 'package:flutter_test/flutter_test.dart';
import 'package:vaultflow/core/services/notification_service.dart';

void main() {
  group('NotificationParserService Tests', () {
    late NotificationParserService parserService;

    setUp(() {
      parserService = NotificationParserService();
    });

    test('Google Pay Notification Parsing', () {
      final result = parserService.parseNotification(
        'Google Pay',
        'Paid ₹350 to Uber India.',
        'com.google.android.apps.nbu.paisa.user',
      );

      expect(result, isNotNull);
      expect(result!.amount, 350.00);
      expect(result.merchant, 'Uber India');
      expect(result.category, 'Transport');
      expect(result.isIncome, isFalse);
      expect(result.tags, containsAll(['notification', 'gpay']));
    });

    test('PhonePe Notification Parsing', () {
      final result = parserService.parseNotification(
        'PhonePe',
        'Sent ₹1,200 to Zomato.',
        'com.phonepe.app',
      );

      expect(result, isNotNull);
      expect(result!.amount, 1200.00);
      expect(result.merchant, 'Zomato');
      expect(result.category, 'Food & Dining');
      expect(result.isIncome, isFalse);
      expect(result.tags, containsAll(['notification', 'phonepe']));
    });

    test('Paytm Notification Parsing', () {
      final result = parserService.parseNotification(
        'Paytm',
        'Paid Rs.450 to JioMart.',
        'net.one97.paytm',
      );

      expect(result, isNotNull);
      expect(result!.amount, 450.00);
      expect(result.merchant, 'JioMart');
      expect(result.category, 'Shopping');
      expect(result.isIncome, isFalse);
      expect(result.tags, containsAll(['notification', 'paytm']));
    });

    test('BHIM Notification Parsing', () {
      final result = parserService.parseNotification(
        'BHIM UPI',
        'Rs. 500 debited from account to Swiggy.',
        'in.org.npci.upiapp',
      );

      expect(result, isNotNull);
      expect(result!.amount, 500.00);
      expect(result.merchant, 'Swiggy');
      expect(result.category, 'Food & Dining');
      expect(result.isIncome, isFalse);
      expect(result.tags, containsAll(['notification', 'bhim']));
    });

    test('Generic Bank App Notification Parsing', () {
      final result = parserService.parseNotification(
        'HDFC Bank MobileBanking',
        '₹25,000 debited at Reliance Digital.',
        'com.hdfc.bank',
      );

      expect(result, isNotNull);
      expect(result!.amount, 25000.00);
      expect(result.merchant, 'Reliance Digital');
      expect(result.category, 'Other');
      expect(result.isIncome, isFalse);
      expect(result.tags, contains('notification'));
    });

    test('Google Pay Credit Notification Parsing', () {
      final result = parserService.parseNotification(
        'Google Pay',
        'Received ₹5,000 from Rahul Sharma.',
        'com.google.android.apps.nbu.paisa.user',
      );

      expect(result, isNotNull);
      expect(result!.amount, 5000.00);
      expect(result.merchant, 'Rahul Sharma');
      expect(result.category, 'Other'); // Non-debit gets standard categorization or other unless income
      expect(result.isIncome, isTrue);
    });

    test('Non-payment Notification Parsing', () {
      final result = parserService.parseNotification(
        'WhatsApp',
        'Hey, did you complete the task?',
        'com.whatsapp',
      );

      expect(result, isNull);
    });

    test('Notification Duplicate Detection', () {
      final first = parserService.parseNotification(
        'Google Pay',
        'Paid ₹350 to Uber India.',
        'com.google.android.apps.nbu.paisa.user',
      );
      expect(first, isNotNull);
      expect(first!.amount, 350.0);

      // Second identical notification should be recognized as duplicate and return null
      final second = parserService.parseNotification(
        'Google Pay',
        'Paid ₹350 to Uber India.',
        'com.google.android.apps.nbu.paisa.user',
      );
      expect(second, isNull);
    });
  });
}

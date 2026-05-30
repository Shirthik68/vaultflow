import 'package:flutter_test/flutter_test.dart';
import 'package:vaultflow/core/services/sms_parser_service.dart';

void main() {
  group('SmsParserService Tests', () {
    late SmsParserService parserService;

    setUp(() {
      parserService = SmsParserService();
    });

    test('HDFC Debit SMS Parsing', () {
      const sms = 'Rs.2,499.00 debited from HDFC a/c ending 9845 at Amazon India.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 2499.00);
      expect(result.merchant, 'Amazon India');
      expect(result.category, 'Shopping');
      expect(result.isIncome, isFalse);
      expect(result.accountNumber, '9845');
      expect(result.bankName, 'HDFC Bank');
    });

    test('SBI Debit SMS Parsing', () {
      const sms = 'Debited by Rs.500.00 from your SBI A/C ending 1234 at Swiggy.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 500.00);
      expect(result.merchant, 'Swiggy');
      expect(result.category, 'Food & Dining');
      expect(result.isIncome, isFalse);
      expect(result.accountNumber, '1234');
      expect(result.bankName, 'SBI');
    });

    test('ICICI Debit SMS Parsing', () {
      const sms = 'Rs.1,250.50 has been debited from your ICICI card ending 5678 at Info: Netflix.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 1250.50);
      expect(result.merchant, 'Netflix');
      expect(result.category, 'Subscriptions');
      expect(result.isIncome, isFalse);
      expect(result.accountNumber, '5678');
      expect(result.bankName, 'ICICI Bank');
    });

    test('Axis Debit SMS Parsing', () {
      const sms = 'INR 8,900.00 debited from your Axis a/c 4321 at Apple Store.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 8900.00);
      expect(result.merchant, 'Apple Store');
      expect(result.category, 'Subscriptions'); // Apple is matched in subscriptions keyword
      expect(result.isIncome, isFalse);
      expect(result.accountNumber, '4321');
      expect(result.bankName, 'Axis Bank');
    });

    test('Kotak Debit SMS Parsing', () {
      const sms = 'Rs.350.00 debited from Kotak a/c ending 8765 to Ola Cabs.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 350.00);
      expect(result.merchant, 'Ola Cabs');
      expect(result.category, 'Transport');
      expect(result.isIncome, isFalse);
      expect(result.accountNumber, '8765');
      expect(result.bankName, 'Kotak Bank');
    });

    test('Generic Debit SMS Parsing', () {
      const sms = 'Paid Rs.150 for petrol at Shell Station.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 150.00);
      expect(result.merchant, 'Shell Station');
      expect(result.category, 'Transport'); // 'fuel' / 'petrol' keywords
      expect(result.isIncome, isFalse);
    });

    test('UPI Pay SMS Parsing', () {
      const sms = 'Paid Rs.350 to Uber via UPI. Ref: 234567890.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 350.00);
      expect(result.merchant, 'Uber');
      expect(result.category, 'Transport');
      expect(result.isIncome, isFalse);
      expect(result.tags, contains('upi'));
    });

    test('UPI Credit SMS Parsing', () {
      const sms = 'Rs.5,000.00 credited to a/c ending 9845 from Rahul Sharma.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 5000.00);
      expect(result.merchant, 'Rahul Sharma');
      expect(result.category, 'Income');
      expect(result.isIncome, isTrue);
      expect(result.bankName, 'Unknown Bank');
    });

    test('Salary Credit SMS Parsing', () {
      const sms = 'Rs.75,000.00 credited to a/c 1234 from Employer Corp NEFT.';
      final result = parserService.parseSms(sms);

      expect(result, isNotNull);
      expect(result!.amount, 75000.00);
      expect(result.merchant, 'Employer Corp NEFT');
      expect(result.category, 'Income');
      expect(result.isIncome, isTrue);
    });

    test('Malformed/Non-transaction SMS Parsing', () {
      const sms = 'Dear customer, your otp for login is 482910. Do not share it.';
      final result = parserService.parseSms(sms);

      expect(result, isNull);
    });

    test('Promo/Offer SMS Rejection', () {
      const sms = 'Dear User, get 50% cashback on your next Swiggy order! Use code SWIGGY50 before tomorrow.';
      final result = parserService.parseSms(sms);
      expect(result, isNull);
    });

    test('Indian Lakhs Format SMS Parsing', () {
      const sms = 'INR 1,23,456.78 debited from a/c 1234 at TATA MOTORS.';
      final result = parserService.parseSms(sms);
      
      expect(result, isNotNull);
      expect(result!.amount, 123456.78);
      expect(result.merchant, 'TATA MOTORS');
      expect(result.isIncome, isFalse);
    });

    test('Federal Bank and IDFC Bank Detection', () {
      const sms1 = 'Rs.850.00 debited from Federal a/c ending 2233 to Jio Fiber.';
      final result1 = parserService.parseSms(sms1);
      expect(result1, isNotNull);
      expect(result1!.bankName, equals('Federal Bank'));

      const sms2 = 'Rs.1,500.00 debited from IDFC A/C 9900 at DMart.';
      final result2 = parserService.parseSms(sms2);
      expect(result2, isNotNull);
      expect(result2!.bankName, equals('IDFC First'));
    });

    test('GPay / PhonePe SMS Format Support', () {
      const sms = 'Paid Rs.120 to Chai Point via GPay. Ref: GP-128821.';
      final result = parserService.parseSms(sms);
      
      expect(result, isNotNull);
      expect(result!.amount, 120.00);
      expect(result.merchant, equals('Chai Point'));
      expect(result.isIncome, isFalse);
    });
  });
}

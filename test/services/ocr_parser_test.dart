import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/services/ocr_service.dart';

void main() {
  group('OcrService Receipt Parser Core Engine Tests', () {
    late OcrService ocrService;

    setUp(() {
      final container = ProviderContainer();
      ocrService = container.read(ocrServiceProvider);
    });

    test('Test 1: Indian Lakhs format parsing and GSTIN detection', () {
      const String text = '''
      SHREE BALAJI SUPERMARKET
      GSTIN: 27AAPCS1401L1Z2
      TEL: 9876543210
      DATE: 2026-05-25
      
      Rice Basmati 5kg       650.00
      Atta Premium 10kg      480.00
      Fortune Oil 5L        1,150.00
      
      SUB TOTAL             2,280.00
      CGST 9%                 205.20
      SGST 9%                 205.20
      GRAND TOTAL           2,690.40
      CASH TENDERED         3,000.00
      CHANGE DUE              309.60
      ''';

      final result = ocrService.parseReceiptText(text, []);

      expect(result.merchantName, equals('SHREE BALAJI SUPERMARKET'));
      expect(result.gstNumber, equals('27AAPCS1401L1Z2'));
      expect(result.totalAmount, equals(2690.40));
      expect(result.taxAmount, closeTo(410.40, 0.01));
      expect(result.category, equals('Shopping'));
      expect(result.confidenceScore, equals(0.95)); // Grand total keyword matched
    });

    test('Test 2: Phone numbers, invoice ID, and year filtering', () {
      const String text = '''
      STARBUCKS CAFE CONNAUGHT PLACE
      INV NO: 9988776655
      PHONE: 919876543210
      DATE: 25/12/2025
      
      Java Chip Frappuccino   345.00
      Double Chocolate Cookie 180.00
      
      TOTAL AMOUNT:           525.00
      PAID VIA CREDIT CARD    525.00
      ''';

      final result = ocrService.parseReceiptText(text, []);

      expect(result.merchantName, equals('STARBUCKS CAFE CONNAUGHT PLACE'));
      expect(result.totalAmount, equals(525.00));
      expect(result.category, equals('Food & Dining'));
      expect(result.gstNumber, isEmpty);
      // Verify that phone number, invoice number, and year "2025" were filtered
      expect(result.totalAmount, isNot(equals(9988776655)));
      expect(result.totalAmount, isNot(equals(919876543210)));
      expect(result.totalAmount, isNot(equals(2025.0)));
    });

    test('Test 3: Cash tendered, discount, and change demotion', () {
      const String text = '''
      DECATHLON SPORTS INDIA
      STORE ID: 12299
      
      Running Shoes Fly       4,500.00
      Socks 3 Pack              450.00
      
      SUBTOTAL                4,950.00
      PROMO DISCOUNT            500.00
      NET AMOUNT              4,450.00
      CASH RECEIVED           5,000.00
      CHANGE RETURNED           550.00
      ''';

      final result = ocrService.parseReceiptText(text, []);

      // NET AMOUNT / GRAND TOTAL should be prioritized over CASH RECEIVED or SUBTOTAL due to scoring
      // Cash received is demoted by -20, Discount is demoted by -30, Subtotal gets +40, Net Amount gets +150
      expect(result.totalAmount, equals(4450.0));
      expect(result.category, equals('Shopping'));
    });

    test('Test 4: Zomato delivery receipt parsing and category mapping', () {
      const String text = '''
      ZOMATO FOOD DELIVERY
      Order ID: #ZOM-99228833
      
      Veg Biryani Triple Pack  720.00
      Delivery Charge           45.00
      GST Charges               36.00
      
      TOTAL BILL               801.00
      ''';

      final result = ocrService.parseReceiptText(text, []);

      expect(result.merchantName, equals('ZOMATO FOOD DELIVERY'));
      expect(result.totalAmount, equals(801.00));
      expect(result.category, equals('Food & Dining'));
    });

    test('Test 5: Uber ride receipt parsing', () {
      const String text = '''
      UBER RIDE SERVICES
      Driver Partner: Suresh Kumar
      
      Trip Fare                280.00
      Toll Charges              50.00
      
      TOTAL FARE:              330.00
      Charged to Paytm Wallet  330.00
      ''';

      final result = ocrService.parseReceiptText(text, []);

      expect(result.merchantName, equals('UBER RIDE SERVICES'));
      expect(result.totalAmount, equals(330.00));
      expect(result.category, equals('Transport'));
    });

    test('Test 6: Utilities bill parsing', () {
      const String text = '''
      RELIANCE ENERGY BROADBAND
      JIO FIBER HIGH SPEED
      
      Plan: 100 Mbps Unlimited  899.00
      Taxes (GST 18%)          161.82
      
      TOTAL PAYABLE            1,060.82
      ''';

      final result = ocrService.parseReceiptText(text, []);

      expect(result.merchantName, equals('RELIANCE ENERGY BROADBAND'));
      expect(result.totalAmount, equals(1060.82));
      expect(result.category, equals('Utilities'));
    });

    test('Test 7: Healthcare/Pharmacy bill parsing', () {
      const String text = '''
      APOLLO PHARMACY BANGALORE
      GSTIN: 29APOLL0011L1Z4
      
      Paracetamol 650mg          45.00
      Cough Syrup                120.00
      
      SUBTOTAL                  165.00
      GST 5%                      8.25
      NET PAYABLE               173.25
      ''';

      final result = ocrService.parseReceiptText(text, []);

      expect(result.merchantName, equals('APOLLO PHARMACY BANGALORE'));
      expect(result.totalAmount, equals(173.25));
      expect(result.category, equals('Healthcare'));
    });

    test('Test 8: Fallback to lower confidence if no total keyword matches', () {
      const String text = '''
      SOME RANDOM SHOP WITHOUT KEYWORDS
      
      150.00
      350.00
      450.00
      ''';

      final result = ocrService.parseReceiptText(text, []);

      expect(result.totalAmount, equals(450.0)); // Highest number is still chosen
      expect(result.confidenceScore, lessThanOrEqualTo(0.70)); // No Grand Total keywords matched
    });
  });
}

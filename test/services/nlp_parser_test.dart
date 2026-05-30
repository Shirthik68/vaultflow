import 'package:flutter_test/flutter_test.dart';
import 'package:vaultflow/core/services/nlp_parser_service.dart';

void main() {
  group('NlpParserService Core Engine Tests', () {
    late NlpParserService parser;

    setUp(() {
      parser = NlpParserService();
    });

    test('Parses classic expense with amount, merchant, and category', () {
      final result = parser.parseCommand('Spent 450 on Zomato lunch today');

      expect(result.amount, equals(450.0));
      expect(result.category, equals('Food & Dining'));
      expect(result.merchant, equals('Zomato'));
      expect(result.isIncome, isFalse);
      expect(result.tags, contains('Zomato'));
    });

    test('Parses classic income with salary keywords and Lakhs/K notation multiplier', () {
      final result = parser.parseCommand('Got salary credit of 75k from Google');

      expect(result.amount, equals(75000.0));
      expect(result.category, equals('Income'));
      expect(result.merchant, equals('Google'));
      expect(result.isIncome, isTrue);
      expect(result.tags, contains('Google'));
    });

    test('Parses micro-SaaS subscription and maps correct category', () {
      final result = parser.parseCommand('Paid 1200 for Netflix premium subscription');

      expect(result.amount, equals(1200.0));
      expect(result.category, equals('Subscriptions'));
      expect(result.merchant, equals('Netflix'));
      expect(result.isIncome, isFalse);
    });

    test('Parses transportation expense and handles alternate currency symbols', () {
      final result = parser.parseCommand('Spent \$1200 on fuel at Shell station');

      expect(result.amount, equals(1200.0));
      expect(result.category, equals('Transport'));
      expect(result.merchant, equals('Shell'));
      expect(result.isIncome, isFalse);
    });

    test('Handles fallback for unrecognized proper noun merchant', () {
      final result = parser.parseCommand('Bought jeans at LeviStore for 2500');

      expect(result.amount, equals(2500.0));
      expect(result.category, equals('Shopping'));
      expect(result.merchant, equals('LeviStore'));
    });
  });
}

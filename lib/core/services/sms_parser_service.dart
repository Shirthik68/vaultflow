import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:telephony/telephony.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/core/services/developer_log_service.dart';

class ParsedTransaction {
  final double amount;
  final String merchant;
  final String category;
  final bool isIncome;
  final String? bankName;
  final String? accountNumber;
  final String? upiId;
  final List<String> tags;
  final DateTime? date;

  ParsedTransaction({
    required this.amount,
    required this.merchant,
    required this.category,
    required this.isIncome,
    this.bankName,
    this.accountNumber,
    this.upiId,
    this.tags = const [],
    this.date,
  });
}

class SmsParserService {
  final Ref? _ref;
  SmsParserService([this._ref]);

  Telephony? _telephonyInstance;
  Telephony get _telephony {
    if (!Platform.isAndroid) {
      throw UnsupportedError('Telephony is only supported on Android platforms.');
    }
    return _telephonyInstance ??= Telephony.instance;
  }

  /// Track processed SMS hashes to prevent duplicate transaction creation
  final Set<String> _processedHashes = {};
  static const int _maxHashHistory = 200;

  // ─── NON-TRANSACTION FILTER ─────────────────────────────────────
  static final RegExp _nonTransactionPattern = RegExp(
    r'\b(otp|password|pin|verify|verification|promo|offer|coupon|cashback\s+earned|won\s+a|congrat|download|update|install|click\s+here|unsubscribe)\b',
    caseSensitive: false,
  );

  // ─── BANK SMS PATTERNS ───────────────────────────────────────────

  static final List<RegExp> _debitPatterns = [
    // HDFC Bank
    RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s*(?:debited|withdrawn|spent)\s*(?:from)?\s*(?:a/c|account)?\s*(?:ending)?\s*(\d{4}).*?(?:at|to|towards|for)\s+(.+?)(?:\.|$)', caseSensitive: false),
    // SBI
    RegExp(r'(?:debited|deducted)\s*(?:by)?\s*Rs\.?\s*([\d,]+\.?\d*).*?(?:a/c|account).*?(\d{4}).*?(?:to|at)\s+(.+?)(?:\.|$)', caseSensitive: false),
    // ICICI
    RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s*(?:has been debited|debited).*?(?:card|a/c).*?(\d{4}).*?(?:at|Info:)\s*(.+?)(?:\.|$)', caseSensitive: false),
    // Axis Bank
    RegExp(r'INR\s*([\d,]+\.?\d*)\s*(?:debited|spent).*?(?:a/c|card).*?(\d{4}).*?(?:at|to)\s+(.+?)(?:\.|$)', caseSensitive: false),
    // Kotak Mahindra Bank
    RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s*(?:debited|withdrawn).*?(?:Kotak|a/c).*?(\d{4}).*?(?:to|at)\s+(.+?)(?:\.|$)', caseSensitive: false),
    // PhonePe / GPay SMS confirmation
    RegExp(r'(?:Rs\.?|₹)\s*([\d,]+\.?\d*)\s*(?:paid|sent)\s*(?:to)\s+(.+?)(?:\s+on\s+|\.|$)', caseSensitive: false),
    // Generic debit pattern (2 groups: amount + merchant)
    RegExp(r'(?:debited|spent|paid|purchase)\s*(?:of|for|by)?\s*(?:Rs\.?|INR)\s*([\d,]+\.?\d*).*?(?:at|to|towards)\s+(.+?)(?:\.|$)', caseSensitive: false),
  ];

  static final List<RegExp> _creditPatterns = [
    // UPI Credit
    RegExp(r'Rs\.?\s*([\d,]+\.?\d*)\s*(?:credited|received|deposited).*?(?:a/c|account).*?(\d{4})?.*?(?:from|by)\s+(.+?)(?:\.|$)', caseSensitive: false),
    // Salary / Transfer Credit
    RegExp(r'(?:credited|received)\s*(?:of|by)?\s*(?:Rs\.?|INR)\s*([\d,]+\.?\d*).*?(?:from|by)\s+(.+?)(?:\.|$)', caseSensitive: false),
    // Generic credit
    RegExp(r'(?:Rs\.?|INR)\s*([\d,]+\.?\d*)\s*(?:credited|deposited|received)', caseSensitive: false),
  ];

  // UPI patterns (GPay, PhonePe, Paytm)
  static final RegExp _upiPattern = RegExp(
    r'(?:paid|sent|received)\s*(?:Rs\.?|INR|₹)?\s*([\d,]+\.?\d*)\s*(?:to|from)\s+(.+?)(?:\s+on\s+UPI|\s+via\s+UPI|\s+via\s+[a-zA-Z]+|\s+on\s+[a-zA-Z]+|\.)',
    caseSensitive: false,
  );

  // ─── PARSE SMS ───────────────────────────────────────────────────

  ParsedTransaction? parseSms(String smsBody) {
    try {
      // Skip non-transaction messages
      if (_nonTransactionPattern.hasMatch(smsBody)) {
        _ref?.read(developerLogProvider.notifier).log('SMS_PARSER', 'Skipped non-transaction SMS (OTP/promo/etc)');
        return null;
      }

      // Check UPI pattern first
      final upiMatch = _upiPattern.firstMatch(smsBody);
      if (upiMatch != null) {
        final amount = _parseAmount(upiMatch.groupCount >= 1 ? upiMatch.group(1) ?? '0' : '0');
        if (amount <= 0) return null;
        final merchant = _cleanMerchant(upiMatch.groupCount >= 2 ? upiMatch.group(2) ?? 'Unknown' : 'Unknown');
        final isIncome = smsBody.toLowerCase().contains('received') ||
            smsBody.toLowerCase().contains('credited');

        final parsed = ParsedTransaction(
          amount: amount,
          merchant: merchant.isNotEmpty ? merchant : 'UPI Transfer',
          category: _categorize(merchant),
          isIncome: isIncome,
          tags: ['upi', 'auto-parsed'],
        );
        _ref?.read(developerLogProvider.notifier).log('SMS_PARSER', 'UPI pattern matched: ${parsed.merchant}, ₹${parsed.amount}');
        return parsed;
      }

      // Check debit patterns
      for (final pattern in _debitPatterns) {
        final match = pattern.firstMatch(smsBody);
        if (match != null) {
          final amount = _parseAmount(_safeGroup(match, 1) ?? '0');
          if (amount <= 0) continue;
          
          // Safe group access: some patterns have 2 groups, some have 3
          String? account;
          String merchantRaw;
          
          if (match.groupCount >= 3) {
            account = _safeGroup(match, 2);
            merchantRaw = _safeGroup(match, 3) ?? 'Unknown';
          } else if (match.groupCount >= 2) {
            merchantRaw = _safeGroup(match, 2) ?? 'Unknown';
          } else {
            merchantRaw = 'Unknown';
          }
          
          final merchant = _cleanMerchant(merchantRaw);

          final parsed = ParsedTransaction(
            amount: amount,
            merchant: merchant.isNotEmpty ? merchant : _detectBank(smsBody),
            category: _categorize(merchant),
            isIncome: false,
            accountNumber: account,
            bankName: _detectBank(smsBody),
            tags: ['sms', 'auto-parsed'],
          );
          _ref?.read(developerLogProvider.notifier).log('SMS_PARSER', 'Debit pattern matched (${parsed.bankName}): ${parsed.merchant}, ₹${parsed.amount}');
          return parsed;
        }
      }

      // Check credit patterns
      for (final pattern in _creditPatterns) {
        final match = pattern.firstMatch(smsBody);
        if (match != null) {
          final amount = _parseAmount(_safeGroup(match, 1) ?? '0');
          if (amount <= 0) continue;
          
          String source;
          if (match.groupCount >= 3) {
            source = _cleanMerchant(_safeGroup(match, 3) ?? 'Unknown');
          } else if (match.groupCount >= 2) {
            source = _cleanMerchant(_safeGroup(match, 2) ?? 'Income');
          } else {
            source = 'Income';
          }

          final parsed = ParsedTransaction(
            amount: amount,
            merchant: source.isNotEmpty ? source : 'Income',
            category: 'Income',
            isIncome: true,
            bankName: _detectBank(smsBody),
            tags: ['sms', 'auto-parsed'],
          );
          _ref?.read(developerLogProvider.notifier).log('SMS_PARSER', 'Credit pattern matched (${parsed.bankName}): ${parsed.merchant}, ₹${parsed.amount}');
          return parsed;
        }
      }
    } catch (e) {
      _ref?.read(developerLogProvider.notifier).log('SMS_PARSER', 'Error parsing SMS: $e');
    }

    return null;
  }

  // ─── READ REAL SMS ───────────────────────────────────────────────

  Future<List<ParsedTransaction>> readRecentSms({int count = 50}) async {
    try {
      if (!Platform.isAndroid) return []; // Non-Android fallback to prevent crash
      
      final messages = await _telephony.getInboxSms(
        columns: [SmsColumn.BODY, SmsColumn.DATE],
        sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
      );

      final parsed = <ParsedTransaction>[];
      for (final msg in messages) {
        if (msg.body != null) {
          final body = msg.body!.toLowerCase();
          if (body.contains('debit') || body.contains('credit') || body.contains('paid') || body.contains('received') || body.contains('sent')) {
            // Duplicate hash check
            final hash = _computeHash(msg.body!);
            if (_processedHashes.contains(hash)) continue;
            
            final result = parseSms(msg.body!);
            if (result != null) {
              _recordHash(hash);
              final withDate = ParsedTransaction(
                amount: result.amount,
                merchant: result.merchant,
                category: result.category,
                isIncome: result.isIncome,
                bankName: result.bankName,
                accountNumber: result.accountNumber,
                upiId: result.upiId,
                tags: result.tags,
                date: msg.date != null ? DateTime.fromMillisecondsSinceEpoch(msg.date!) : null,
              );
              parsed.add(withDate);
              if (parsed.length >= count) break;
            }
          }
        }
      }
      return parsed;
    } catch (e) {
      debugPrint('SMS reading error: $e');
      return [];
    }
  }

  /// Listen for incoming SMS in foreground
  void listenForSms(void Function(ParsedTransaction) onTransaction) {
    if (!Platform.isAndroid) return; // Non-Android safety boundary
    
    try {
      _telephony.listenIncomingSms(
        onNewMessage: (SmsMessage message) {
          if (message.body != null) {
            // Duplicate hash check
            final hash = _computeHash(message.body!);
            if (_processedHashes.contains(hash)) return;
            
            final result = parseSms(message.body!);
            if (result != null) {
              _recordHash(hash);
              onTransaction(result);
            }
          }
        },
        listenInBackground: false,
      );
    } catch (_) {
      // Prevent listener startup exceptions from crashing foreground apps
    }
  }

  // ─── DEMO MODE ───────────────────────────────────────────────────

  /// Simulate parsing an SMS (for demo when permissions denied)
  ParsedTransaction? simulateSms() {
    const mockMessages = [
      'Rs.2,499.00 debited from a/c ending 9845 at Amazon India.',
      'Rs.520.00 spent on card ending 1278 at Swiggy Mumbai.',
      'INR 1,500.00 credited to a/c ending 9845 from NEFT-Salary.',
      'Rs.899 debited from Kotak a/c to Netflix Subscription.',
      'Paid Rs.350 to Uber via UPI. Ref: 234567890.',
      'Rs.45,000 credited to a/c 9845 from Employer Corp NEFT.',
    ];

    final index = DateTime.now().second % mockMessages.length;
    return parseSms(mockMessages[index]);
  }

  // ─── HELPERS ─────────────────────────────────────────────────────

  /// Safe regex group access — returns null if group index exceeds groupCount
  String? _safeGroup(RegExpMatch match, int index) {
    if (index > match.groupCount) return null;
    return match.group(index);
  }

  /// Parse amount string supporting Indian Lakhs format (1,23,456.78)
  double _parseAmount(String raw) {
    final cleaned = raw.replaceAll(',', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  String _cleanMerchant(String raw) {
    String cleaned = raw
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.toLowerCase().startsWith('info ')) {
      cleaned = cleaned.substring(5).trim();
    }
    // Remove trailing reference numbers
    cleaned = cleaned.replaceAll(RegExp(r'\s+\d{6,}$'), '').trim();
    return cleaned;
  }

  String _detectBank(String smsBody) {
    final lower = smsBody.toLowerCase();
    if (lower.contains('hdfc')) return 'HDFC Bank';
    if (lower.contains('sbi') || lower.contains('state bank')) return 'SBI';
    if (lower.contains('icici')) return 'ICICI Bank';
    if (lower.contains('axis')) return 'Axis Bank';
    if (lower.contains('kotak')) return 'Kotak Bank';
    if (lower.contains('yes bank')) return 'Yes Bank';
    if (lower.contains('pnb') || lower.contains('punjab national')) return 'PNB';
    if (lower.contains('bob') || lower.contains('baroda')) return 'BOB';
    if (lower.contains('canara')) return 'Canara Bank';
    if (lower.contains('union')) return 'Union Bank';
    if (lower.contains('indusind')) return 'IndusInd Bank';
    if (lower.contains('federal')) return 'Federal Bank';
    if (lower.contains('idfc')) return 'IDFC First';
    if (lower.contains('rbl')) return 'RBL Bank';
    return 'Unknown Bank';
  }

  String _categorize(String merchant) {
    final lower = merchant.toLowerCase();

    // Food & Dining
    if (_containsAny(lower, ['swiggy', 'zomato', 'uber eats', 'domino', 'mcdon', 'kfc', 'pizza', 'restaurant', 'cafe', 'starbucks', 'dunkin', 'biryani', 'food'])) {
      return 'Food & Dining';
    }

    // Transport
    if (_containsAny(lower, ['uber', 'ola', 'rapido', 'metro', 'irctc', 'redbus', 'fuel', 'petrol', 'diesel', 'parking', 'shell'])) {
      return 'Transport';
    }

    // Subscriptions / Entertainment
    if (_containsAny(lower, ['netflix', 'spotify', 'prime', 'hotstar', 'youtube', 'apple', 'icloud', 'google one', 'disney'])) {
      return 'Subscriptions';
    }

    // Shopping
    if (_containsAny(lower, ['amazon', 'flipkart', 'myntra', 'ajio', 'nykaa', 'meesho', 'mall', 'shop'])) {
      return 'Shopping';
    }

    // Utilities
    if (_containsAny(lower, ['electricity', 'water', 'gas', 'broadband', 'jio', 'airtel', 'vi ', 'bsnl', 'phone', 'mobile', 'recharge'])) {
      return 'Utilities';
    }

    // Investments
    if (_containsAny(lower, ['sip', 'mutual fund', 'zerodha', 'groww', 'paytm money', 'upstox', 'demat', 'nps', 'ppf'])) {
      return 'Investments';
    }

    // Healthcare
    if (_containsAny(lower, ['hospital', 'pharma', 'medic', 'doctor', 'clinic', 'apollo', 'practo'])) {
      return 'Healthcare';
    }

    // Education
    if (_containsAny(lower, ['school', 'college', 'university', 'course', 'udemy', 'coursera', 'tuition'])) {
      return 'Education';
    }

    return 'Other';
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  /// Compute a simple hash of SMS content for dedup
  String _computeHash(String smsBody) {
    // Use first 100 chars + length as a fast fingerprint
    final truncated = smsBody.length > 100 ? smsBody.substring(0, 100) : smsBody;
    return '${truncated.hashCode}_${smsBody.length}';
  }

  void _recordHash(String hash) {
    _processedHashes.add(hash);
    // Prune old hashes to prevent unbounded memory growth
    if (_processedHashes.length > _maxHashHistory) {
      _processedHashes.remove(_processedHashes.first);
    }
  }
}

final smsParserServiceProvider = Provider<SmsParserService>((ref) {
  return SmsParserService(ref);
});

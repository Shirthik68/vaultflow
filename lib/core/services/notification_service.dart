import 'dart:collection';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultflow/core/services/sms_parser_service.dart';

class NotificationParserService {
  static const _channel = MethodChannel('com.shirthik.vaultflow/notifications');

  /// Duplicate detection: track recent notification hashes
  final Queue<String> _recentHashes = Queue();
  static const int _maxHashHistory = 50;

  // ─── PAYMENT APP PATTERNS ────────────────────────────────────────

  static final RegExp _googlePayPattern = RegExp(
    r'(?:Paid|Received)\s*₹\s*([\d,]+\.?\d*)\s*(?:to|from)\s+(.+?)(?:\.|$)',
    caseSensitive: false,
  );

  static final RegExp _phonePePattern = RegExp(
    r'(?:Paid|Received|Sent)\s*₹\s*([\d,]+\.?\d*)\s*(?:to|from)\s+(.+?)(?:\.|$)',
    caseSensitive: false,
  );

  static final RegExp _paytmPattern = RegExp(
    r'(?:Paid|Received)\s*(?:Rs\.?|₹)\s*([\d,]+\.?\d*)\s*(?:to|from)\s+(.+?)(?:\.|$)',
    caseSensitive: false,
  );

  static final RegExp _bhimPattern = RegExp(
    r'(?:Rs\.?|₹)\s*([\d,]+\.?\d*)\s*(?:debited|credited|sent|received)(?:\s+from\s+account)?\s+(?:to|from)\s+(.+?)(?:\.|$)',
    caseSensitive: false,
  );

  // Generic bank app notification
  static final RegExp _bankAppPattern = RegExp(
    r'(?:Rs\.?|₹|INR)\s*([\d,]+\.?\d*)\s*(?:debited|credited|withdrawn|deposited).*?(?:at|to|from)\s+(.+?)(?:\.|$)',
    caseSensitive: false,
  );

  // ─── PARSE NOTIFICATION ──────────────────────────────────────────

  ParsedTransaction? parseNotification(String title, String body, String packageName) {
    try {
      final text = '$title $body';
      
      // Duplicate check
      final hash = _computeHash(text);
      if (_recentHashes.contains(hash)) return null;
      _recordHash(hash);

      // Detect source app
      final isGPay = packageName.contains('com.google.android.apps.nbu.paisa.user');
      final isPhonePe = packageName.contains('com.phonepe.app');
      final isPaytm = packageName.contains('net.one97.paytm');
      final isBHIM = packageName.contains('in.org.npci.upiapp');

      RegExp? pattern;
      if (isGPay) {
        pattern = _googlePayPattern;
      } else if (isPhonePe) {
        pattern = _phonePePattern;
      } else if (isPaytm) {
        pattern = _paytmPattern;
      } else if (isBHIM) {
        pattern = _bhimPattern;
      } else {
        pattern = _bankAppPattern;
      }

      final match = pattern.firstMatch(text);
      if (match == null) return null;

      final amount = _parseAmount(match.groupCount >= 1 ? match.group(1) ?? '0' : '0');
      if (amount <= 0) return null;
      
      final merchant = _cleanMerchant(match.groupCount >= 2 ? match.group(2) ?? 'Unknown' : 'Unknown');
      final isIncome = text.toLowerCase().contains('received') ||
          text.toLowerCase().contains('credited');

      final tags = <String>['notification', 'auto-parsed'];
      if (isGPay) tags.add('gpay');
      if (isPhonePe) tags.add('phonepe');
      if (isPaytm) tags.add('paytm');
      if (isBHIM) tags.add('bhim');

      return ParsedTransaction(
        amount: amount,
        merchant: merchant.isNotEmpty ? merchant : 'Unknown',
        category: _categorize(merchant),
        isIncome: isIncome,
        tags: tags,
      );
    } catch (_) {
      return null;
    }
  }

  // ─── PLATFORM CHANNEL ───────────────────────────────────────────

  Future<bool> isNotificationListenerEnabled() async {
    try {
      if (!Platform.isAndroid) return false;
      final result = await _channel.invokeMethod<bool>('isListenerEnabled');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openNotificationListenerSettings() async {
    try {
      if (!Platform.isAndroid) return;
      await _channel.invokeMethod<void>('openListenerSettings');
    } catch (_) {
      // Fallback: no platform channel available
    }
  }

  void setNotificationHandler(void Function(Map<String, dynamic>) handler) {
    if (!Platform.isAndroid) return;
    
    try {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onNotificationReceived') {
          final data = Map<String, dynamic>.from(call.arguments as Map);
          handler(data);
        }
      });
    } catch (_) {
      // Guard against handler setup issues on unsupported/partially-supported environments
    }
  }

  // ─── DEMO MODE ───────────────────────────────────────────────────

  ParsedTransaction? simulateNotification() {
    const mockNotifications = [
      {'title': 'Google Pay', 'body': 'Paid ₹350 to Uber India', 'pkg': 'com.google.android.apps.nbu.paisa.user'},
      {'title': 'PhonePe', 'body': 'Sent ₹1,200 to Zomato', 'pkg': 'com.phonepe.app'},
      {'title': 'Paytm', 'body': 'Paid Rs.450 to JioMart', 'pkg': 'net.one97.paytm'},
      {'title': 'HDFC Bank', 'body': '₹25,000 credited to your account from NEFT', 'pkg': 'com.hdfc.bank'},
      {'title': 'Google Pay', 'body': 'Received ₹5,000 from Rahul Sharma', 'pkg': 'com.google.android.apps.nbu.paisa.user'},
    ];

    final index = DateTime.now().second % mockNotifications.length;
    final mock = mockNotifications[index];
    return parseNotification(mock['title']!, mock['body']!, mock['pkg']!);
  }

  // ─── HELPERS ─────────────────────────────────────────────────────

  double _parseAmount(String raw) {
    return double.tryParse(raw.replaceAll(',', '').trim()) ?? 0.0;
  }

  String _cleanMerchant(String raw) {
    return raw
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _categorize(String merchant) {
    final lower = merchant.toLowerCase();
    if (_any(lower, ['swiggy', 'zomato', 'food', 'restaurant', 'cafe', 'domino', 'kfc', 'pizza'])) return 'Food & Dining';
    if (_any(lower, ['uber', 'ola', 'rapido', 'metro', 'fuel', 'shell'])) return 'Transport';
    if (_any(lower, ['amazon', 'flipkart', 'myntra', 'shop', 'mart'])) return 'Shopping';
    if (_any(lower, ['netflix', 'spotify', 'prime', 'hotstar', 'youtube'])) return 'Subscriptions';
    if (_any(lower, ['electricity', 'water', 'gas', 'broadband', 'jio', 'airtel', 'recharge'])) return 'Utilities';
    return 'Other';
  }

  bool _any(String text, List<String> keys) => keys.any((k) => text.contains(k));

  String _computeHash(String text) {
    final truncated = text.length > 100 ? text.substring(0, 100) : text;
    return '${truncated.hashCode}_${text.length}';
  }

  void _recordHash(String hash) {
    _recentHashes.addLast(hash);
    if (_recentHashes.length > _maxHashHistory) {
      _recentHashes.removeFirst();
    }
  }
}

final notificationParserServiceProvider = Provider<NotificationParserService>((ref) {
  return NotificationParserService();
});

import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:vaultflow/shared/models/ocr_scan_model.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/shared/repositories/ocr_history_repository.dart';
import 'package:vaultflow/core/services/developer_log_service.dart';

/// Exception thrown when OCR processing fails
class OcrScanException implements Exception {
  final String message;
  final String? technicalDetails;

  OcrScanException(this.message, {this.technicalDetails});

  @override
  String toString() => 'OcrScanException: $message';
}

class OCRTextBox {
  final String text;
  final double x;
  final double y;
  final double width;
  final double height;

  OCRTextBox({
    required this.text,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });
}

class OCRResult {
  final String merchantName;
  final double totalAmount;
  final String gstNumber;
  final double taxAmount;
  final Map<String, double> items;
  final String category;
  final List<OCRTextBox> boundingBoxes;
  final double confidenceScore;
  final String debugLog;

  OCRResult({
    required this.merchantName,
    required this.totalAmount,
    required this.gstNumber,
    required this.taxAmount,
    required this.items,
    required this.category,
    required this.boundingBoxes,
    this.confidenceScore = 1.0,
    this.debugLog = "Direct Template Extraction Match",
  });
}

class OcrService {
  final Ref _ref;
  final _uuid = const Uuid();

  OcrService(this._ref);

  /// Scan receipt from camera or gallery image file.
  /// Throws OcrScanException if image is null/missing or OCR fails.
  Future<OCRResult> scanReceipt({File? imageFile}) async {
    if (imageFile == null || !await imageFile.exists()) {
      throw OcrScanException(
        'No receipt image provided',
        technicalDetails: 'imageFile was null or does not exist on disk',
      );
    }

    try {
      _ref.read(developerLogProvider.notifier).log('OCR', 'Starting scan on file: ${imageFile.path}');
      final inputImage = InputImage.fromFile(imageFile);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

      String rawText = recognizedText.text;
      List<OCRTextBox> boundingBoxes = [];

      // Extract boxes for visual highlight (raw pixel coordinates)
      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          final rect = line.boundingBox;
          boundingBoxes.add(
            OCRTextBox(
              text: line.text,
              x: rect.left.toDouble(),
              y: rect.top.toDouble(),
              width: rect.width.toDouble(),
              height: rect.height.toDouble(),
            ),
          );
        }
      }

      await textRecognizer.close();

      if (rawText.trim().isEmpty) {
        throw OcrScanException(
          'No text detected in image',
          technicalDetails: 'ML Kit returned empty recognized text',
        );
      }

      // Parse with advanced candidate scoring
      final result = parseReceiptText(rawText, boundingBoxes);

      await _saveOcrAndTransaction(result, rawText);
      return result;
    } catch (e) {
      if (e is OcrScanException) rethrow;
      throw OcrScanException(
        'Receipt scanning failed',
        technicalDetails: e.toString(),
      );
    }
  }

  Future<void> _saveOcrAndTransaction(OCRResult result, String rawText) async {
    try {
      final ocrUid = _uuid.v4();
      final txnUid = _uuid.v4();

      // 1. Save to OCR scan records
      final ocrRecord = OcrScanModel.create(
        uid: ocrUid,
        merchantName: result.merchantName,
        totalAmount: result.totalAmount,
        taxAmount: result.taxAmount,
        gstNumber: result.gstNumber.isNotEmpty ? result.gstNumber : null,
        rawText: rawText,
        itemNames: result.items.keys.toList(),
        itemAmounts: result.items.values.toList(),
        category: result.category,
        associatedTransactionUid: txnUid,
        receiptDate: DateTime.now(),
      );
      await _ref.read(ocrHistoryRepositoryProvider).add(ocrRecord);
      
      _ref.read(developerLogProvider.notifier).log(
        'OCR', 
        'Saved OCR scan: ${result.merchantName}, ₹${result.totalAmount} (Confidence: ${(result.confidenceScore * 100).toStringAsFixed(0)}%)'
      );

      // 2. Add to actual transaction list (updates database & ref.invalidateSelf)
      await _ref.read(transactionNotifierProvider.notifier).addTransaction(
        title: result.merchantName,
        amount: result.totalAmount,
        category: result.category,
        date: DateTime.now(),
        isIncome: false,
        icon: _getCategoryIcon(result.category),
        tags: ['OCR-Scan', if (result.gstNumber.isNotEmpty) 'GST-Verified'],
        merchant: result.merchantName,
        source: 'ocr',
        ocrScanId: ocrUid,
      );
    } catch (dbError) {
      throw OcrScanException(
        'Database save failed after OCR scan',
        technicalDetails: dbError.toString(),
      );
    }
  }

  /// Public parser for direct testing and external invocation.
  /// Extracts merchant, total amount, GST, tax, and line items from raw receipt text.
  OCRResult parseReceiptText(String rawText, List<OCRTextBox> boundingBoxes) {
    final lines = rawText.split('\n');
    final StringBuffer debugBuf = StringBuffer();
    debugBuf.writeln("=== VaultFlow OCR Parser Debug Log ===");
    debugBuf.writeln("Raw Text Length: ${rawText.length} characters");
    debugBuf.writeln("Total Lines Detected: ${lines.length}");

    // 1. Merchant Detection — first non-noise line in the top section
    String merchantName = "Unknown Merchant";
    for (var line in lines.take(7)) {
      final sanitized = line.trim();
      if (sanitized.length > 2 && 
          !_isMetadataLine(sanitized) &&
          !RegExp(r'^\d+$').hasMatch(sanitized) &&
          !_looksLikeGSTIN(sanitized)) {
        merchantName = sanitized;
        break;
      }
    }
    debugBuf.writeln("Extracted Merchant: $merchantName");

    // 2. GST Number Detection — exactly 15 alphanumeric characters matching GSTIN pattern
    final gstRegex = RegExp(r'\b(\d{2}[A-Z]{5}\d{4}[A-Z]{1}[A-Z\d]{1}[Z]{1}[A-Z\d]{1})\b');
    final gstMatch = gstRegex.firstMatch(rawText.toUpperCase());
    String gstNumber = gstMatch?.group(1) ?? "";
    if (gstNumber.isNotEmpty) {
      debugBuf.writeln("Extracted GSTIN: $gstNumber");
    } else {
      debugBuf.writeln("No GSTIN detected.");
    }

    // 3. Price Candidates Extraction & Advanced Scoring
    // Supports Indian Lakhs format: 1,23,456.78 and standard: 12,345.78
    final priceRegex = RegExp(
      r'(?:₹|Rs\.?|INR)?\s*(\d{1,2}(?:,\d{2})*(?:,\d{3})?(?:\.\d{1,2})?|\d+(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)\b'
    );
    final matches = priceRegex.allMatches(rawText);
    
    final List<Map<String, dynamic>> candidates = [];
    
    for (final match in matches) {
      final rawAmountStr = match.group(0)!;
      final numericPartStr = match.group(1)!.replaceAll(',', '');
      final amount = double.tryParse(numericPartStr);
      
      if (amount == null || amount <= 0.0) continue;
      
      // ── Filter Phase: reject obvious false positives ──
      
      // Phone numbers: 10+ digit sequences
      if (numericPartStr.length >= 10) {
        debugBuf.writeln("REJECTED '$rawAmountStr' ($amount) — phone number/ID (${numericPartStr.length} digits)");
        continue;
      }
      
      // GSTIN embedded numbers
      if (_isNearGSTIN(rawText, match.start)) {
        debugBuf.writeln("REJECTED '$rawAmountStr' ($amount) — adjacent to GSTIN");
        continue;
      }
      
      // Year numbers in date context
      if (_isYearInDate(rawText, match, amount)) {
        debugBuf.writeln("REJECTED '$rawAmountStr' ($amount) — date year");
        continue;
      }
      
      // Invoice/bill numbers
      if (_isNearInvoiceId(rawText, match.start)) {
        debugBuf.writeln("REJECTED '$rawAmountStr' ($amount) — invoice/bill number");
        continue;
      }
      
      // Excessively large amounts (> ₹5,00,000)
      if (amount > 500000.0) {
        debugBuf.writeln("REJECTED '$rawAmountStr' ($amount) — excessively large");
        continue;
      }

      // ── Scoring Phase ──
      double score = 0.0;

      // Extract the exact line of text containing this candidate match
      final lineStart = rawText.lastIndexOf('\n', match.start);
      final lineEnd = rawText.indexOf('\n', match.end);
      final lineText = rawText.substring(
        lineStart == -1 ? 0 : lineStart + 1,
        lineEnd == -1 ? rawText.length : lineEnd,
      ).toLowerCase();

      // Extract the line immediately above for split keyword/amount layouts
      String prevLineText = '';
      if (lineStart > 0) {
        final prevLineStart = rawText.lastIndexOf('\n', lineStart - 1);
        prevLineText = rawText.substring(
          prevLineStart == -1 ? 0 : prevLineStart + 1,
          lineStart,
        ).toLowerCase();
      }

      final immediateContext = '$prevLineText | $lineText';

      // 1. High Confidence: same line or preceding line matching
      if (_containsAny(immediateContext, ['grand total', 'total amount', 'net payable', 'amount paid', 'final amount', 'bill amount', 'total payable', 'net amount', 'net'])) {
        score += 180.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) +180 pts (IMMEDIATE GRAND TOTAL keyword)");
      } else if (_containsAny(immediateContext, ['total', 'due', 'final', 'balance due', 'you pay'])) {
        score += 100.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) +100 pts (IMMEDIATE TOTAL keyword)");
      } else if (_containsAny(immediateContext, ['subtotal', 'sub total', 'sub-total'])) {
        score += 50.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) +50 pts (IMMEDIATE SUBTOTAL keyword)");
      }

      // High Confidence: same line demotions
      if (_containsAny(lineText, ['cgst', 'sgst', 'igst', 'vat', 'tax', 'cess'])) {
        score -= 100.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) -100 pts (SAME-LINE TAX keyword)");
      }
      if (_containsAny(lineText, ['change due', 'change', 'cash tendered', 'cash received', 'cash paid', 'tender', 'returned'])) {
        score -= 100.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) -100 pts (SAME-LINE CHANGE/CASH keyword)");
      }
      if (_containsAny(lineText, ['discount', 'savings', 'you saved'])) {
        score -= 80.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) -80 pts (SAME-LINE DISCOUNT keyword)");
      }

      // 2. Proximity/Vicinity Proximity Matching (broader search window)
      final int startIdx = max(0, match.start - 50);
      final int endIdx = min(rawText.length, match.end + 20);
      final surroundingText = rawText.substring(startIdx, endIdx).toLowerCase();

      if (score == 0.0) { // Only fallback to vicinity matching if immediate check yielded nothing
        if (_containsAny(surroundingText, ['grand total', 'total amount', 'net payable', 'amount paid', 'final amount', 'bill amount', 'total payable', 'net amount', 'net'])) {
          score += 50.0;
          debugBuf.writeln("Candidate '$rawAmountStr' ($amount) +50 pts (VICINITY GRAND TOTAL keyword)");
        } else if (_containsAny(surroundingText, ['total', 'due', 'final', 'balance due', 'you pay'])) {
          score += 30.0;
          debugBuf.writeln("Candidate '$rawAmountStr' ($amount) +30 pts (VICINITY TOTAL keyword)");
        } else if (_containsAny(surroundingText, ['subtotal', 'sub total', 'sub-total'])) {
          score += 15.0;
          debugBuf.writeln("Candidate '$rawAmountStr' ($amount) +15 pts (VICINITY SUBTOTAL keyword)");
        }
      }

      // Proximity/Vicinity demotions (smaller penalties)
      if (_containsAny(surroundingText, ['cgst', 'sgst', 'igst', 'vat', 'tax', 'cess'])) {
        score -= 15.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) -15 pts (VICINITY TAX keyword)");
      }
      if (_containsAny(surroundingText, ['change due', 'change', 'cash tendered', 'cash paid', 'tender'])) {
        score -= 10.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) -10 pts (VICINITY CHANGE/CASH keyword)");
      }

      // Position scoring — totals appear in the bottom portion of receipts
      final relativePosition = match.start / rawText.length;
      if (relativePosition > 0.65) {
        score += 35.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) +35 pts (bottom 35%)");
      } else if (relativePosition > 0.4) {
        score += 15.0;
        debugBuf.writeln("Candidate '$rawAmountStr' ($amount) +15 pts (middle section)");
      }
      
      // Amount magnitude scoring — very small amounts (< ₹10) are unlikely totals
      if (amount < 10.0) {
        score -= 15.0;
      } else if (amount >= 100.0) {
        score += 5.0; // Slight boost for realistic receipt totals
      }

      candidates.add({
        'amount': amount,
        'raw': rawAmountStr,
        'score': score,
      });
    }

    candidates.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));

    double totalAmount = 0.0;
    double confidenceScore = 0.30;
    
    if (candidates.isNotEmpty) {
      final best = candidates.first;
      totalAmount = best['amount'] as double;
      final double bestScore = best['score'] as double;
      
      if (bestScore >= 150) {
        confidenceScore = 0.95;
      } else if (bestScore >= 80) {
        confidenceScore = 0.85;
      } else if (bestScore >= 30) {
        confidenceScore = 0.70;
      } else if (bestScore > 0) {
        confidenceScore = 0.50;
      } else {
        confidenceScore = 0.35;
      }
      
      debugBuf.writeln("SELECTED: '${best['raw']}' (₹$totalAmount) with score ${best['score']} — Confidence: ${(confidenceScore * 100).toStringAsFixed(0)}%");
      
      // Log runner-up candidates
      for (int i = 1; i < min(candidates.length, 4); i++) {
        debugBuf.writeln("  Runner-up #$i: '${candidates[i]['raw']}' (₹${candidates[i]['amount']}) score: ${candidates[i]['score']}");
      }
    } else {
      debugBuf.writeln("WARNING: No price candidates found in receipt text.");
    }

    // 4. Tax Detection
    double taxAmount = 0.0;
    final taxRegex = RegExp(r'(?:cgst|sgst|igst|vat|tax|cess)(?:\s*\d+\s*%)?[\s:₹rs\.]*(\d+(?:[.,]\d{2})?)', caseSensitive: false);
    final taxMatches = taxRegex.allMatches(rawText);
    for (final m in taxMatches) {
      final taxVal = double.tryParse(m.group(1)!.replaceAll(',', ''));
      if (taxVal != null && taxVal > 0 && taxVal < totalAmount) {
        taxAmount += taxVal;
      }
    }
    debugBuf.writeln("Aggregated Taxes: ₹$taxAmount");

    // 5. Line Items Detection
    final Map<String, double> items = {};
    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.toLowerCase().contains("total") || 
          trimmed.toLowerCase().contains("gst") || 
          trimmed.toLowerCase().contains("tax") ||
          trimmed.toLowerCase().contains("change") ||
          trimmed.toLowerCase().contains("cash")) {
        continue;
      }
      final priceMatch = RegExp(r'(\d+[\.,]\d{2})').firstMatch(trimmed);
      if (priceMatch != null) {
        final priceStr = priceMatch.group(1)!;
        final price = double.tryParse(priceStr.replaceAll(',', ''));
        final name = trimmed.replaceAll(priceStr, '').replaceAll(RegExp(r'[:₹\s]+'), ' ').trim();
        if (price != null && price > 0 && price < totalAmount && name.length > 2) {
          items[name] = price;
        }
      }
    }
    
    String category = _categorizeMerchant(merchantName);

    _ref.read(developerLogProvider.notifier).log('OCR', debugBuf.toString());

    return OCRResult(
      merchantName: merchantName,
      totalAmount: totalAmount,
      gstNumber: gstNumber,
      taxAmount: taxAmount,
      items: items,
      category: category,
      boundingBoxes: boundingBoxes,
      confidenceScore: confidenceScore,
      debugLog: debugBuf.toString(),
    );
  }

  // ─── Helper: check if a line is metadata (date, phone, invoice, etc.) ──
  bool _isMetadataLine(String line) {
    final lower = line.toLowerCase();
    return lower.contains("tax") || 
           lower.contains("gst") ||
           lower.contains("invoice") || 
           lower.contains("bill no") ||
           lower.contains("tel") || 
           lower.contains("phone") ||
           lower.contains("fax") ||
           lower.contains("date") ||
           lower.contains("order") ||
           lower.contains("receipt") ||
           RegExp(r'^\+?\d[\d\s\-]{8,}$').hasMatch(line.trim()); // Phone number line
  }

  // ─── Helper: check if string looks like a GSTIN ──
  bool _looksLikeGSTIN(String text) {
    return RegExp(r'\d{2}[A-Z]{5}\d{4}[A-Z]{1}[A-Z\d]{1}[Z]{1}[A-Z\d]{1}').hasMatch(text.toUpperCase());
  }

  // ─── Helper: check if match position is near a GSTIN ──
  bool _isNearGSTIN(String rawText, int matchStart) {
    final searchStart = max(0, matchStart - 30);
    final searchEnd = min(rawText.length, matchStart + 30);
    final vicinity = rawText.substring(searchStart, searchEnd).toUpperCase();
    return RegExp(r'GSTIN|GST\s*NO|GST\s*NUMBER').hasMatch(vicinity);
  }

  // ─── Helper: check if amount looks like a year in a date ──
  bool _isYearInDate(String rawText, RegExpMatch match, double amount) {
    final intAmount = amount.toInt();
    if (intAmount < 2020 || intAmount > 2030) return false;
    // Check if the year appears in a date pattern near this match
    final searchStart = max(0, match.start - 15);
    final searchEnd = min(rawText.length, match.end + 5);
    final vicinity = rawText.substring(searchStart, searchEnd);
    return RegExp(r'\d{1,2}[-/\.]\d{1,2}[-/\.]' + intAmount.toString()).hasMatch(vicinity) ||
           RegExp(intAmount.toString() + r'[-/\.]\d{1,2}[-/\.]\d{1,2}').hasMatch(vicinity);
  }

  // ─── Helper: check if match is near invoice/bill number keywords ──
  bool _isNearInvoiceId(String rawText, int matchStart) {
    final searchStart = max(0, matchStart - 30);
    final searchEnd = min(rawText.length, matchStart + 10);
    final vicinity = rawText.substring(searchStart, searchEnd).toLowerCase();
    return RegExp(r'invoice|inv[\s:#\-]|bill\s*no|receipt\s*no|order\s*no|ref[\s:#\-]|sku|hsn|sac').hasMatch(vicinity);
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((k) => text.contains(k));
  }

  String _categorizeMerchant(String merchant) {
    final m = merchant.toLowerCase();
    if (_containsAny(m, ["starbucks", "zomato", "swiggy", "restaurant", "cafe", "food", "pizza", "biryani", "domino", "kfc", "mcdonald", "burger"])) {
      return "Food & Dining";
    } else if (_containsAny(m, ["uber", "ola", "metro", "petrol", "fuel", "irctc", "shell", "indian oil", "hp", "bharat petroleum", "rapido"])) {
      return "Transport";
    } else if (_containsAny(m, ["netflix", "spotify", "prime", "youtube", "hotstar", "disney", "apple"])) {
      return "Subscriptions";
    } else if (_containsAny(m, ["amazon", "flipkart", "myntra", "decathlon", "store", "mall", "nykaa", "ajio", "meesho"])) {
      return "Shopping";
    } else if (_containsAny(m, ["electricity", "water", "bill", "wifi", "telecom", "jio", "airtel", "broadband", "bsnl"])) {
      return "Utilities";
    } else if (_containsAny(m, ["hospital", "pharma", "medic", "doctor", "clinic", "apollo", "practo"])) {
      return "Healthcare";
    }
    return "Shopping";
  }

  String _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food & dining':
        return 'restaurant';
      case 'transport':
        return 'directions_car';
      case 'subscriptions':
        return 'movie';
      case 'investments':
        return 'trending_up';
      case 'utilities':
        return 'router';
      case 'income':
        return 'wallet';
      case 'shopping':
        return 'shopping_basket';
      case 'healthcare':
        return 'local_hospital';
      default:
        return 'wallet';
    }
  }
}

final ocrServiceProvider = Provider<OcrService>((ref) {
  return OcrService(ref);
});

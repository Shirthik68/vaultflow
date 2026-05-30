import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ParsedCommand {
  final double amount;
  final String category;
  final String merchant;
  final String note;
  final bool isIncome;
  final List<String> tags;

  ParsedCommand({
    required this.amount,
    required this.category,
    required this.merchant,
    required this.note,
    required this.isIncome,
    required this.tags,
  });
}

/// Advanced local Natural Language Processing (NLP) financial parser.
/// Parses freeform text descriptions (dictated or typed) to dynamically extract
/// transaction amount, type, category, and merchant details with zero simulation.
class NlpParserService {
  ParsedCommand parseCommand(String text) {
    final lower = text.toLowerCase().trim();

    // 1. Amount Extraction (extracts integers, decimals, currency prefixes/suffixes and K/L multipliers)
    double amount = 0.0;
    final amountReg = RegExp(
      r'(?:rs\.?|rupees|inr|₹|\$)?\s*(\d+(?:,\d{3})*(?:\.\d+)?)\s*(?:k|thousand|l|lakh|rupees|bucks)?',
      caseSensitive: false,
    );

    final match = amountReg.firstMatch(lower);
    if (match != null) {
      final valueStr = match.group(1)!.replaceAll(',', '');
      double val = double.tryParse(valueStr) ?? 0.0;
      
      final matchStr = match.group(0)!;
      if (matchStr.endsWith('k') || lower.contains('$valueStr k') || lower.contains('${valueStr}k') || lower.contains('thousand')) {
        val *= 1000;
      } else if (matchStr.endsWith('l') || lower.contains('$valueStr l') || lower.contains('${valueStr}l') || lower.contains('lakh')) {
        val *= 100000;
      }
      amount = val;
    }

    // 2. Transaction Type detection
    bool isIncome = false;
    final incomeKeywords = ['salary', 'earned', 'credit', 'received', 'gift', 'bonus', 'refund', 'cashback', 'inward', 'paycheck', 'deposited'];
    if (incomeKeywords.any((k) => lower.contains(k))) {
      isIncome = true;
    }

    // 3. Category matching dictionary
    String category = 'Other';
    final categoriesMap = {
      'Food & Dining': ['zomato', 'swiggy', 'restaurant', 'dinner', 'lunch', 'breakfast', 'cafe', 'starbucks', 'coffee', 'food', 'pizza', 'burger', 'dining', 'eating', 'bar', 'drink', 'swiggyone'],
      'Shopping': ['amazon', 'flipkart', 'myntra', 'groceries', 'supermarket', 'cloth', 'shoe', 'mall', 'bought', 'purchase', 'shopping', 'grocery', 'blinkit', 'zepto', 'dmart', 'retail'],
      'Transport': ['uber', 'ola', 'taxi', 'auto', 'metro', 'fuel', 'petrol', 'diesel', 'shell', 'travel', 'flight', 'train', 'bus', 'transport', 'cab', 'rapido'],
      'Utilities': ['electricity', 'water', 'gas', 'bill', 'recharge', 'mobile', 'wifi', 'internet', 'utilities', 'bsnl', 'jio', 'airtel', 'power'],
      'Subscriptions': ['netflix', 'spotify', 'youtube', 'premium', 'prime', 'icloud', 'chatgpt', 'copilot', 'canva', 'subscription', 'membership', 'hotstar', 'disney', 'figma', 'adobe', 'zoom'],
      'Investments': ['mutual fund', 'stock', 'sip', 'shares', 'crypto', 'bitcoin', 'invested', 'gold', 'savings', 'groww', 'zerodha', 'angelone', 'etmoney'],
      'Income': ['salary', 'earned', 'received', 'bonus', 'gift', 'paycheck', 'pay', 'cashback']
    };

    String? matchedCategory;
    for (final entry in categoriesMap.entries) {
      if (entry.value.any((k) => lower.contains(k))) {
        matchedCategory = entry.key;
        break;
      }
    }
    
    if (matchedCategory != null) {
      category = matchedCategory;
    } else if (isIncome) {
      category = 'Income';
    }

    // 4. Merchant extraction (multi-tiered matching strategy)
    String merchant = '';

    // Tier A: Check for known corporate brands first (high-precision dictionary mapping)
    final brandMap = {
      'netflix': 'Netflix',
      'spotify': 'Spotify',
      'youtube': 'YouTube Premium',
      'zomato': 'Zomato',
      'swiggy': 'Swiggy',
      'amazon': 'Amazon',
      'uber': 'Uber',
      'ola': 'Ola',
      'shell': 'Shell',
      'google': 'Google',
      'levistore': 'LeviStore',
      'canva': 'Canva Pro',
      'microsoft': 'Microsoft 365',
      'apple': 'Apple',
      'starbucks': 'Starbucks',
    };

    for (final entry in brandMap.entries) {
      if (lower.contains(entry.key)) {
        merchant = entry.value;
        break;
      }
    }

    // Tier B: Prepositional Context Analysis (at/on/to/towards/from/for MERCHANT)
    if (merchant.isEmpty) {
      final words = text.split(RegExp(r'\s+'));
      final prepositions = ['at', 'on', 'to', 'towards', 'from', 'for'];
      final stopwords = ['the', 'a', 'an', 'rs', 'rupees', 'rupee', 'bucks', 'cash', 'money', 'today', 'yesterday', 'evening', 'night', 'lunch', 'dinner', 'premium', 'subscription', 'bill'];

      for (int i = 0; i < words.length - 1; i++) {
        final currentWord = words[i].toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
        if (prepositions.contains(currentWord)) {
          // Look at next word
          String target = words[i + 1];
          String targetClean = target.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
          
          // Skip articles (e.g. "at a restaurant" -> skip "a", check "restaurant")
          if (stopwords.contains(targetClean.toLowerCase()) && i < words.length - 2) {
            target = words[i + 2];
            targetClean = target.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
          }

          if (targetClean.isNotEmpty && !stopwords.contains(targetClean.toLowerCase())) {
            merchant = _capitalize(targetClean);
            break;
          }
        }
      }
    }

    // Tier C: Proper Noun Scanner
    if (merchant.isEmpty) {
      final words = text.split(' ');
      for (final w in words) {
        final cleanWord = w.replaceAll(RegExp(r'[^a-zA-Z]'), '');
        if (cleanWord.isNotEmpty && 
            cleanWord[0] == cleanWord[0].toUpperCase() && 
            words.indexOf(w) > 0 && 
            !['Rs', 'Rupees', 'USD', 'INR', 'Spent', 'Paid', 'Bought', 'Got', 'For', 'On', 'At', 'To', 'From'].contains(cleanWord)) {
          merchant = cleanWord;
          break;
        }
      }
    }

    // Tier D: Fallbacks
    if (merchant.isEmpty) {
      merchant = isIncome ? 'Income Source' : 'Other Merchant';
    }

    // 5. Note & Tags compilation
    final note = 'AI-Parsed: "$text"';
    final tags = <String>['AI-Parsed'];
    if (merchant.isNotEmpty && merchant != 'Income Source' && merchant != 'Other Merchant') {
      tags.add(merchant.split(' ')[0]);
    }

    return ParsedCommand(
      amount: amount,
      category: category,
      merchant: merchant,
      note: note,
      isIncome: isIncome,
      tags: tags,
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return '';
    return s.split(' ').map((w) {
      if (w.isEmpty) return '';
      return w[0].toUpperCase() + w.substring(1);
    }).join(' ');
  }
}

final nlpParserServiceProvider = Provider<NlpParserService>((ref) {
  return NlpParserService();
});

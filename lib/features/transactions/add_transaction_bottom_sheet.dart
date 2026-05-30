import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/core/services/permission_service.dart';
import 'package:vaultflow/core/services/ocr_service.dart';
import 'package:vaultflow/core/widgets/ocr_scanner_overlay.dart';
import 'package:vaultflow/core/widgets/voice_wave_widget.dart';
import 'package:vaultflow/core/services/nlp_parser_service.dart';

class AddTransactionBottomSheet extends ConsumerStatefulWidget {
  final bool startOcr;
  final bool startVoice;

  const AddTransactionBottomSheet({
    super.key,
    this.startOcr = false,
    this.startVoice = false,
  });

  @override
  ConsumerState<AddTransactionBottomSheet> createState() => _AddTransactionBottomSheetState();
}

class _AddTransactionBottomSheetState extends ConsumerState<AddTransactionBottomSheet>
    with SingleTickerProviderStateMixin {
  double _amount = 500.0;
  bool _isIncome = false;
  String _selectedCategory = 'Food & Dining';
  String _note = '';
  final List<String> _tags = [];
  bool _voiceListening = false;
  bool _receiptAttached = false;
  bool _isScanningReceipt = false;
  List<OCRTextBox> _detectedBoxes = [];
  late TextEditingController _amountController;
  late TextEditingController _voiceInputController;

  late AnimationController _voiceWaveController;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Food & Dining', 'icon': Icons.restaurant_rounded, 'color': Colors.purple},
    {'name': 'Investments', 'icon': Icons.trending_up_rounded, 'color': Colors.green},
    {'name': 'Subscriptions', 'icon': Icons.movie_outlined, 'color': Colors.cyan},
    {'name': 'Transport', 'icon': Icons.directions_car_rounded, 'color': Colors.blue},
    {'name': 'Utilities', 'icon': Icons.electrical_services_rounded, 'color': Colors.orange},
    {'name': 'Shopping', 'icon': Icons.shopping_basket_rounded, 'color': Colors.teal},
  ];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: '500');
    _voiceInputController = TextEditingController();
    _voiceWaveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    if (widget.startOcr) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _attachReceipt();
      });
    } else if (widget.startVoice) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _toggleVoiceListening();
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _voiceInputController.dispose();
    _voiceWaveController.dispose();
    super.dispose();
  }

  void _toggleVoiceListening() {
    HapticFeedback.mediumImpact();
    setState(() {
      _voiceListening = !_voiceListening;
      if (_voiceListening) {
        _voiceWaveController.repeat();
        _voiceInputController.clear();
      } else {
        _voiceWaveController.stop();
      }
    });
  }

  void _parseVoiceInput(String text) {
    if (text.trim().isEmpty) return;
    
    final parser = ref.read(nlpParserServiceProvider);
    final result = parser.parseCommand(text);

    setState(() {
      _amount = result.amount;
      _amountController.text = result.amount > 0 ? result.amount.toStringAsFixed(0) : '0';
      
      if (_categories.any((c) => c['name'] == result.category)) {
        _selectedCategory = result.category;
      }
      
      _isIncome = result.isIncome;
      _note = result.note;
      
      _tags.clear();
      _tags.addAll(result.tags);
      _receiptAttached = false;
      _voiceListening = false;
    });

    _voiceWaveController.stop();
    HapticFeedback.heavyImpact();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.elevatedCardBg,
        duration: const Duration(seconds: 2),
        content: Text(
          'AI Parsed: ₹${result.amount.toStringAsFixed(0)} in ${result.category} (${result.isIncome ? "Income" : "Expense"})',
          style: const TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _attachReceipt() async {
    final permissionState = ref.read(permissionProvider);
    if (!permissionState.hasCameraPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppTheme.elevatedCardBg,
          content: Text('Please enable "Holographic OCR Camera" in settings first!'),
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();

    // ─── Image Picker Integration ──────────────────────────────────────
    XFile? pickedFile;
    try {
      final picker = ImagePicker();
      pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
    } catch (e) {
      debugPrint('Error picking image: $e');
    }

    if (pickedFile == null) {
      return;
    }

    final File imageFile = File(pickedFile.path);

    setState(() {
      _isScanningReceipt = true;
      _detectedBoxes = [];
    });

    try {
      final ocrFuture = ref.read(ocrServiceProvider).scanReceipt(imageFile: imageFile);
      
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted && _isScanningReceipt) {
        setState(() {
          _detectedBoxes = [
            OCRTextBox(text: 'MERCHANT', x: 0.35, y: 0.1, width: 0.3, height: 0.04),
          ];
        });
      }
      
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted && _isScanningReceipt) {
        setState(() {
          _detectedBoxes.addAll([
            OCRTextBox(text: 'ITEMS DETECTED', x: 0.15, y: 0.3, width: 0.35, height: 0.03),
            OCRTextBox(text: 'TAX 5%', x: 0.15, y: 0.48, width: 0.25, height: 0.03),
          ]);
        });
      }

      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted && _isScanningReceipt) {
        setState(() {
          _detectedBoxes.addAll([
            OCRTextBox(text: 'TOTAL AMOUNT', x: 0.15, y: 0.65, width: 0.4, height: 0.04),
            OCRTextBox(text: '₹450.00', x: 0.68, y: 0.65, width: 0.2, height: 0.04),
          ]);
        });
      }

      final result = await ocrFuture;
      
      if (mounted && _isScanningReceipt) {
        setState(() {
          _amount = result.totalAmount;
          _amountController.text = result.totalAmount.toStringAsFixed(0);
          _selectedCategory = result.category;
          _note = 'OCR: ${result.merchantName} Receipt';
          _tags.clear();
          _tags.add('OCR-Scan');
          _tags.add(result.merchantName.split(' ')[0]);
          _receiptAttached = true;
          _isScanningReceipt = false;
          _detectedBoxes = [];
        });
        HapticFeedback.mediumImpact();
        Future.delayed(const Duration(milliseconds: 100), () {
          HapticFeedback.mediumImpact();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScanningReceipt = false;
          _detectedBoxes = [];
        });
      }
    }
  }

  Future<void> _saveTransaction() async {
    if (_amount <= 0) return;
    HapticFeedback.mediumImpact();

    await ref.read(transactionNotifierProvider.notifier).addTransaction(
      title: _note.isNotEmpty ? _note : (_isIncome ? 'Cash Inflow' : 'Cash Outflow'),
      amount: _amount,
      category: _selectedCategory,
      date: DateTime.now(),
      isIncome: _isIncome,
      icon: _isIncome ? 'wallet' : _getCategoryIcon(_selectedCategory),
      tags: _tags,
      merchant: _note.isNotEmpty ? _note : null,
      source: _receiptAttached ? 'ocr' : (_voiceListening ? 'voice' : 'manual'),
    );

    if (mounted) {
      Navigator.pop(context);
    }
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
      default:
        return 'wallet';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return GlassCard(
      glowColor: _isIncome ? AppTheme.income : AppTheme.accent,
      borderRadius: 36.0,
      padding: EdgeInsets.zero,
      child: Container(
        height: size.height * 0.85,
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: AppTheme.cardBg.withOpacity(0.9),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(36.0),
            topRight: Radius.circular(36.0),
          ),
        ),
        child: Column(
          children: [
            // Top Drag indicator bar
            Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Top Header: Title and Save
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Record Ledger',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(color: Colors.white10),

            Expanded(
              child: ListView(
                children: [
                  const SizedBox(height: 16),

                  if (_isScanningReceipt) ...[
                    const SizedBox(height: 12),
                    Container(
                      height: 260,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.grey.shade900,
                                      Colors.black,
                                    ],
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.camera,
                                    color: Colors.white10,
                                    size: 64,
                                  ),
                                ),
                              ),
                            ),
                            OCRScannerOverlay(
                              isScanning: _isScanningReceipt,
                              detectedBoxes: _detectedBoxes,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Income vs Expense Segmented Control Switch
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.elevatedCardBg,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildSwitchItem('Expense', !_isIncome, AppTheme.expense),
                          _buildSwitchItem('Income', _isIncome, AppTheme.income),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Dynamic Keyboard-Driven Amount Input & Slider combo
                  Center(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '₹',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: _isIncome ? AppTheme.income : AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IntrinsicWidth(
                              child: TextFormField(
                                controller: _amountController,
                                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                      fontSize: 48,
                                      fontWeight: FontWeight.w900,
                                      color: _isIncome ? AppTheme.income : AppTheme.textPrimary,
                                    ),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: (val) {
                                  final double? parsed = double.tryParse(val);
                                  if (parsed != null) {
                                    setState(() {
                                      _amount = parsed.clamp(0.0, 1000000.0);
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Slider(
                          value: _amount.clamp(50.0, 20000.0),
                          min: 50,
                          max: 20000,
                          divisions: 399,
                          activeColor: _isIncome ? AppTheme.income : AppTheme.accent,
                          inactiveColor: AppTheme.border,
                          onChanged: (val) {
                            setState(() {
                              _amount = val;
                              _amountController.text = val.toStringAsFixed(0);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Interactive categories selector
                  Text(
                    'CHOOSE CORE SEGMENT',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 10,
                          letterSpacing: 1.5,
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSel = _selectedCategory == cat['name'];
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setState(() {
                              _selectedCategory = cat['name'];
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: isSel ? cat['color'].withOpacity(0.12) : AppTheme.cardBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSel ? cat['color'] : AppTheme.border,
                                width: isSel ? 1.5 : 1.0,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  cat['icon'],
                                  color: isSel ? cat['color'] : AppTheme.textSecondary,
                                  size: 24,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  cat['name'],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                                    color: isSel ? AppTheme.textPrimary : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Voice & Receipt Floating Mock options
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Voice command trigger
                      GestureDetector(
                        onTap: _toggleVoiceListening,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: _voiceListening ? AppTheme.accentCyan.withOpacity(0.15) : AppTheme.cardBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _voiceListening ? AppTheme.accentCyan : AppTheme.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _voiceListening ? Icons.mic : Icons.mic_none,
                                color: _voiceListening ? AppTheme.accentCyan : AppTheme.textSecondary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _voiceListening ? 'Listening...' : 'Voice Entry',
                                style: TextStyle(
                                  color: _voiceListening ? AppTheme.textPrimary : AppTheme.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Receipt upload trigger
                      GestureDetector(
                        onTap: _attachReceipt,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: _receiptAttached ? AppTheme.income.withOpacity(0.15) : AppTheme.cardBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _receiptAttached ? AppTheme.income : AppTheme.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _receiptAttached ? Icons.check_circle : Icons.camera_alt_outlined,
                                color: _receiptAttached ? AppTheme.income : AppTheme.textSecondary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _receiptAttached ? 'Attached' : 'Add Receipt',
                                style: TextStyle(
                                  color: _receiptAttached ? AppTheme.textPrimary : AppTheme.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Voice recognition active waveform canvas (Holographic Dynamic NLP Command Box)
                  if (_voiceListening) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.elevatedCardBg,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.accentCyan.withOpacity(0.3)),
                        boxShadow: AppTheme.premiumGlow(AppTheme.accentCyan, opacity: 0.05, radius: 16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'AI VOICE / TEXT NLP COMMAND',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                  color: AppTheme.accentCyan,
                                ),
                              ),
                              VoiceWaveWidget(isActive: _voiceListening),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _voiceInputController,
                            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: 'Speak or type (e.g. "Spent 1200 on fuel at Shell today")',
                              hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                              border: InputBorder.none,
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.send_rounded, color: AppTheme.accentCyan, size: 20),
                                onPressed: () => _parseVoiceInput(_voiceInputController.text),
                              ),
                            ),
                            onSubmitted: _parseVoiceInput,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'OR TRY A QUICK DYNAMIC COMMAND CHIP:',
                            style: TextStyle(fontSize: 8, color: AppTheme.textSecondary, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildVoiceChip('Spent 450 on Zomato lunch'),
                              _buildVoiceChip('Paid 1200 on fuel at Shell'),
                              _buildVoiceChip('Got salary credit of 75000'),
                              _buildVoiceChip('Bought groceries at Amazon for 2300'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Note text field
                  TextField(
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: _note.isNotEmpty ? _note : 'Transaction notes (e.g. Swiggy order)',
                      hintStyle: const TextStyle(color: AppTheme.textSecondary),
                      filled: true,
                      fillColor: AppTheme.elevatedCardBg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: AppTheme.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: AppTheme.border),
                      ),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _note = val;
                      });
                    },
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),

            // Confirm Ledger Add button
            GestureDetector(
              onTap: _saveTransaction,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  gradient: _isIncome ? AppTheme.incomeGradient : AppTheme.accentGradient,
                  boxShadow: AppTheme.premiumGlow(
                    _isIncome ? AppTheme.income : AppTheme.accent,
                    opacity: 0.35,
                    radius: 20,
                  ),
                ),
                child: Center(
                  child: Text(
                    'Confirm Ledger Transaction',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchItem(String label, bool isSelected, Color activeColor) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _isIncome = (label == 'Income');
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: isSelected ? activeColor.withOpacity(0.15) : Colors.transparent,
          border: isSelected ? Border.all(color: activeColor.withOpacity(0.3)) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? activeColor : AppTheme.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceChip(String cmd) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _voiceInputController.text = cmd;
        _parseVoiceInput(cmd);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.border),
        ),
        child: Text(
          '"$cmd"',
          style: const TextStyle(color: AppTheme.accentLight, fontSize: 9, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

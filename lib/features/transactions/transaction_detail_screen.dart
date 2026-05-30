import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';

class TransactionDetailScreen extends ConsumerStatefulWidget {
  final TransactionModel transaction;
  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  ConsumerState<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends ConsumerState<TransactionDetailScreen> {
  bool _isEditing = false;
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  late TextEditingController _tagController;
  late String _selectedCategory;
  late DateTime _selectedDate;
  late bool _isIncome;
  late List<String> _tags;

  final List<String> _categories = [
    'Food & Dining',
    'Transport',
    'Subscriptions',
    'Investments',
    'Utilities',
    'Shopping',
    'Income'
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.transaction.title);
    _amountController = TextEditingController(text: widget.transaction.amount.toString());
    _noteController = TextEditingController(text: widget.transaction.note ?? '');
    _tagController = TextEditingController();
    _selectedCategory = widget.transaction.category;
    _selectedDate = widget.transaction.date;
    _isIncome = widget.transaction.isIncome;
    _tags = List.from(widget.transaction.tags);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    
    if (title.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppTheme.elevatedCardBg,
          content: Text('Please enter a valid title and amount'),
        ),
      );
      return;
    }

    final updatedTxn = widget.transaction
      ..title = title
      ..amount = amount
      ..category = _selectedCategory
      ..date = _selectedDate
      ..isIncome = _isIncome
      ..note = _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null
      ..tags = _tags;

    await ref.read(transactionNotifierProvider.notifier).updateTransaction(updatedTxn);
    HapticFeedback.mediumImpact();

    setState(() {
      _isEditing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppTheme.elevatedCardBg,
          content: Text('Transaction updated successfully'),
        ),
      );
    }
  }

  Future<void> _handleDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.elevatedCardBg,
        title: const Text('Confirm Deletion', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to delete this transaction permanently from your ledger?', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.expense),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(transactionNotifierProvider.notifier).deleteTransaction(widget.transaction.id);
      HapticFeedback.mediumImpact();
      if (mounted) {
        context.pop();
      }
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : 'Details'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (!_isEditing) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppTheme.accentCyan),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.expense),
              onPressed: _handleDelete,
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.check, color: AppTheme.income),
              onPressed: _handleSave,
            ),
            IconButton(
              icon: const Icon(Icons.close, color: AppTheme.textSecondary),
              onPressed: () {
                setState(() {
                  _isEditing = false;
                });
              },
            ),
          ]
        ],
      ),
      body: Stack(
        children: [
          // Ambient Glow Background
          Positioned(
            top: -size.height * 0.1,
            right: -size.width * 0.3,
            child: Container(
              width: size.width * 0.9,
              height: size.width * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accent.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              // Header Card containing amount and category icon
              GlassCard(
                glowColor: _isIncome ? AppTheme.income : AppTheme.accent,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (_isIncome ? AppTheme.income : AppTheme.accent).withOpacity(0.12),
                      ),
                      child: Icon(
                        _isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                        color: _isIncome ? AppTheme.income : AppTheme.accentLight,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!_isEditing) ...[
                      Text(
                        '${_isIncome ? "+" : "-"}${"₹"}${double.parse(_amountController.text).toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: 36,
                              color: _isIncome ? AppTheme.income : AppTheme.textPrimary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _titleController.text,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ] else ...[
                      // Editable title & amount
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('₹', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: size.width * 0.4,
                            child: TextField(
                              controller: _amountController,
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
                              decoration: const InputDecoration(border: InputBorder.none, hintText: '0.00'),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(hintText: 'Enter title...'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Transaction Info Section
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRowItem(
                      icon: Icons.category_outlined,
                      label: 'Category',
                      value: _isEditing
                          ? DropdownButton<String>(
                              value: _selectedCategory,
                              dropdownColor: AppTheme.elevatedCardBg,
                              underline: const SizedBox(),
                              style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
                              onChanged: (String? val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedCategory = val;
                                  });
                                }
                              },
                              items: _categories.map((c) {
                                return DropdownMenuItem(value: c, child: Text(c));
                              }).toList(),
                            )
                          : Text(_selectedCategory, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                    ),
                    const Divider(color: Colors.white10, height: 24),
                    _buildRowItem(
                      icon: Icons.calendar_month_outlined,
                      label: 'Date & Time',
                      value: GestureDetector(
                        onTap: () async {
                          if (!_isEditing) return;
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              _selectedDate = picked;
                            });
                          }
                        },
                        child: Text(
                          DateFormat('dd MMMM yyyy').format(_selectedDate),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _isEditing ? AppTheme.accentCyan : AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const Divider(color: Colors.white10, height: 24),
                    _buildRowItem(
                      icon: Icons.compare_arrows_outlined,
                      label: 'Flow Type',
                      value: _isEditing
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ChoiceChip(
                                  label: const Text('Expense'),
                                  selected: !_isIncome,
                                  onSelected: (val) {
                                    setState(() {
                                      _isIncome = !val;
                                    });
                                  },
                                ),
                                const SizedBox(width: 8),
                                ChoiceChip(
                                  label: const Text('Income'),
                                  selected: _isIncome,
                                  onSelected: (val) {
                                    setState(() {
                                      _isIncome = val;
                                    });
                                  },
                                ),
                              ],
                            )
                          : Text(_isIncome ? 'Income Source' : 'Outgoing Expense',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _isIncome ? AppTheme.income : AppTheme.expense,
                              )),
                    ),
                    const Divider(color: Colors.white10, height: 24),
                    _buildRowItem(
                      icon: Icons.source_outlined,
                      label: 'Data Source',
                      value: Text(widget.transaction.source?.toUpperCase() ?? 'MANUAL',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.accentCyan,
                          )),
                    ),
                    if (widget.transaction.bankName != null) ...[
                      const Divider(color: Colors.white10, height: 24),
                      _buildRowItem(
                        icon: Icons.account_balance_outlined,
                        label: 'Bank Feed',
                        value: Text(widget.transaction.bankName!, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Notes Card
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MEMO / PERSONAL NOTES',
                      style: TextStyle(color: AppTheme.accentLight, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    if (!_isEditing)
                      Text(
                        _noteController.text.isNotEmpty ? _noteController.text : 'No notes attached to this ledger transaction.',
                        style: TextStyle(
                          color: _noteController.text.isNotEmpty ? AppTheme.textPrimary : AppTheme.textSecondary.withOpacity(0.5),
                          height: 1.4,
                          fontSize: 13,
                        ),
                      )
                    else
                      TextField(
                        controller: _noteController,
                        maxLines: 3,
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: 'Add an optional memo...',
                          border: InputBorder.none,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tags Section
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TAGS / LABELS',
                      style: TextStyle(color: AppTheme.accentLight, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._tags.map((tag) => Chip(
                              label: Text(tag, style: const TextStyle(fontSize: 11)),
                              backgroundColor: AppTheme.elevatedCardBg,
                              onDeleted: _isEditing
                                  ? () {
                                      setState(() {
                                        _tags.remove(tag);
                                      });
                                    }
                                  : null,
                            )),
                        if (_isEditing)
                          SizedBox(
                            width: 120,
                            height: 36,
                            child: TextField(
                              controller: _tagController,
                              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12),
                              decoration: const InputDecoration(
                                hintText: '+ Add tag',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onSubmitted: (_) => _addTag(),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRowItem({required IconData icon, required String label, required Widget value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: AppTheme.textSecondary, size: 18),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          ],
        ),
        value,
      ],
    );
  }
}

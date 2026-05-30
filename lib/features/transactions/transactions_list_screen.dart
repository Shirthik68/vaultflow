import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:vaultflow/core/theme/app_theme.dart';
import 'package:vaultflow/core/widgets/glass_card.dart';
import 'package:vaultflow/shared/models/transaction_model.dart';
import 'package:vaultflow/shared/providers/transaction_provider.dart';
import 'package:vaultflow/features/transactions/transaction_detail_screen.dart';
import 'package:vaultflow/core/widgets/error_widget.dart';

class TransactionsListScreen extends ConsumerStatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  ConsumerState<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

class _TransactionsListScreenState extends ConsumerState<TransactionsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'Date'; // Date, Amount, Category
  bool _sortAscending = false;

  final List<String> _categories = [
    'All',
    'Food & Dining',
    'Transport',
    'Subscriptions',
    'Investments',
    'Utilities',
    'Shopping',
    'Income'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TransactionModel> _filterAndSort(List<TransactionModel> txns) {
    List<TransactionModel> filtered = List.from(txns);

    // 1. Search Query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              t.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              (t.merchant != null && t.merchant!.toLowerCase().contains(_searchQuery.toLowerCase())))
          .toList();
    }

    // 2. Category Filter
    if (_selectedCategory != 'All') {
      filtered = filtered.where((t) => t.category.toLowerCase() == _selectedCategory.toLowerCase()).toList();
    }

    // 3. Sorting
    filtered.sort((a, b) {
      int comparison = 0;
      if (_sortBy == 'Date') {
        comparison = a.date.compareTo(b.date);
      } else if (_sortBy == 'Amount') {
        comparison = a.amount.compareTo(b.amount);
      } else if (_sortBy == 'Category') {
        comparison = a.category.compareTo(b.category);
      }
      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  // Groups transactions by Month Year for Section headers (e.g., "May 2026")
  Map<String, List<TransactionModel>> _groupTransactions(List<TransactionModel> txns) {
    final Map<String, List<TransactionModel>> groups = {};
    for (final txn in txns) {
      final header = DateFormat('MMMM yyyy').format(txn.date);
      groups.putIfAbsent(header, () => []).add(txn);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final txnsAsync = ref.watch(transactionNotifierProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Transactions Ledger',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
              color: AppTheme.accentCyan,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              setState(() {
                _sortAscending = !_sortAscending;
              });
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, color: AppTheme.textPrimary),
            onSelected: (value) {
              setState(() {
                _sortBy = value;
              });
            },
            color: AppTheme.elevatedCardBg,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Date', child: Text('Sort by Date', style: TextStyle(color: AppTheme.textPrimary))),
              const PopupMenuItem(value: 'Amount', child: Text('Sort by Amount', style: TextStyle(color: AppTheme.textPrimary))),
              const PopupMenuItem(value: 'Category', child: Text('Sort by Category', style: TextStyle(color: AppTheme.textPrimary))),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background ambient spot glow
          Positioned(
            bottom: -size.height * 0.1,
            right: -size.width * 0.3,
            child: Container(
              width: size.width * 0.9,
              height: size.width * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accent.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Column(
            children: [
              // Search & Filter header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search merchant, title or categories...',
                      hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.5)),
                      prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                  ),
                ),
              ),

              // Horizontal Category Filter chips
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _selectedCategory = cat;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            gradient: isSelected ? AppTheme.accentGradient : null,
                            color: isSelected ? null : AppTheme.cardBg,
                            border: Border.all(
                              color: isSelected ? Colors.transparent : AppTheme.border,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              cat,
                              style: TextStyle(
                                color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Main ledger body list
              Expanded(
                child: txnsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppTheme.accentCyan),
                  ),
                  error: (err, stack) => AppErrorWidget(
                    title: 'Ledger Retrieval Failure',
                    message: 'We were unable to load your transaction ledger from the secure local database.',
                    technicalDetails: err.toString(),
                    actionLabel: 'Refresh ledger',
                    onRetry: () => ref.read(transactionNotifierProvider.notifier).refresh(),
                  ),
                  data: (txns) {
                    final filteredList = _filterAndSort(txns);
                    if (filteredList.isEmpty) {
                      return _buildEmptyState();
                    }

                    final grouped = _groupTransactions(filteredList);

                    return RefreshIndicator(
                      color: AppTheme.accentCyan,
                      backgroundColor: AppTheme.elevatedCardBg,
                      onRefresh: () => ref.read(transactionNotifierProvider.notifier).refresh(),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        itemCount: grouped.keys.length,
                        itemBuilder: (context, sectionIndex) {
                          final sectionHeader = grouped.keys.elementAt(sectionIndex);
                          final sectionItems = grouped[sectionHeader]!;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 20.0, bottom: 10.0, left: 4.0),
                                child: Text(
                                  sectionHeader.toUpperCase(),
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: AppTheme.accentLight,
                                        letterSpacing: 1.5,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                              ...List.generate(sectionItems.length, (itemIndex) {
                                final txn = sectionItems[itemIndex];
                                return _buildSwipeableTile(txn);
                              }),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeableTile(TransactionModel txn) {
    return Dismissible(
      key: Key(txn.uid),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) async {
        final notifier = ref.read(transactionNotifierProvider.notifier);
        await notifier.deleteTransaction(txn.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppTheme.elevatedCardBg,
              content: Text('Deleted "${txn.title}" successfully'),
              action: SnackBarAction(
                label: 'UNDO',
                textColor: AppTheme.accentCyan,
                onPressed: () async {
                  await notifier.addTransaction(
                    title: txn.title,
                    amount: txn.amount,
                    category: txn.category,
                    date: txn.date,
                    isIncome: txn.isIncome,
                    icon: txn.icon,
                    tags: txn.tags,
                    isRecurring: txn.isRecurring,
                    merchant: txn.merchant,
                    upiId: txn.upiId,
                    bankName: txn.bankName,
                    source: txn.source ?? 'manual',
                    note: txn.note,
                  );
                },
              ),
            ),
          );
        }
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.expense.withOpacity(0.8),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline, color: AppTheme.textPrimary, size: 28),
      ),
      child: _buildTransactionTile(txn),
    );
  }

  Widget _buildTransactionTile(TransactionModel txn) {
    IconData getIcon(String category) {
      switch (category.toLowerCase()) {
        case 'food & dining':
          return Icons.restaurant_rounded;
        case 'investments':
          return Icons.trending_up_rounded;
        case 'subscriptions':
          return Icons.movie_outlined;
        case 'transport':
          return Icons.directions_car_rounded;
        case 'utilities':
          return Icons.electrical_services_rounded;
        case 'shopping':
          return Icons.shopping_basket_rounded;
        default:
          return Icons.wallet_rounded;
      }
    }

    Color getIconColor(String category) {
      switch (category.toLowerCase()) {
        case 'food & dining':
          return Colors.purple;
        case 'investments':
          return Colors.green;
        case 'subscriptions':
          return Colors.cyan;
        case 'transport':
          return Colors.blue;
        case 'utilities':
          return Colors.orange;
        case 'shopping':
          return Colors.teal;
        default:
          return AppTheme.accentLight;
      }
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionDetailScreen(transaction: txn),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: getIconColor(txn.category).withOpacity(0.1),
                  ),
                  child: Icon(
                    getIcon(txn.category),
                    color: getIconColor(txn.category),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      txn.title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          txn.category,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                        ),
                        if (txn.source != null && txn.source != 'manual') ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.accentCyan.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              txn.source!.toUpperCase(),
                              style: const TextStyle(color: AppTheme.accentCyan, fontSize: 8, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${txn.isIncome ? "+" : "-"}${txn.isIncome ? "" : "₹"}${txn.amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: txn.isIncome ? AppTheme.income : AppTheme.textPrimary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('dd MMM').format(txn.date),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.cardBg,
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(
                Icons.search_off_outlined,
                color: AppTheme.textSecondary,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No matches found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'We couldn\'t find any transactions fitting your current filters or query. Try resetting filters.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                setState(() {
                  _searchController.clear();
                  _searchQuery = '';
                  _selectedCategory = 'All';
                });
              },
              child: const Text('Reset Filters', style: TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

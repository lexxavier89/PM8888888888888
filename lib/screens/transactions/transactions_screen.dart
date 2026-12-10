import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../models/transaction.dart';
import '../wallets/quick_add_popup.dart';
import '../../utils/number_formatter.dart';
import '../../l10n/app_localizations.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _selectedFilter = 'All';
  String? _selectedWalletFilter;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final totalIncome = appState.monthlyIncome;
    final totalExpense = appState.monthlyExpenses;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(totalIncome, totalExpense),
          Expanded(
            child: Column(
              children: [
                _buildFilterTabs(),
                Expanded(
                  child: _buildTransactionsList(appState),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: const Color(0xFF28A99E),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showQuickAddPopup(context, showTransfer: false),
            customBorder: const CircleBorder(),
            child: const Icon(
              Icons.add,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader(double income, double expense) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 25,
        right: 25,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4FB9AF), Color(0xFF025043)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).get('transactions'),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _showQuickAddPopup(context, showTransfer: true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        AppLocalizations.of(context).get('add_transaction'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF025043),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/settings');
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.settings,
                        size: 18,
                        color: Color(0xFF4FB9AF),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF025043),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).get('income'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₱${income.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF802025),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).get('expense'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₱${expense.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(21),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: Color(0xFF4B5563),
              ),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).get('search_transactions'),
                hintStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Color(0xFF9CA3AF),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Color(0xFF9CA3AF),
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    // Removed - now part of header
    return const SizedBox.shrink();
  }

  Widget _buildFilterTabs() {
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 25),
        children: [
          _buildFilterChip(AppLocalizations.of(context).get('all')),
          const SizedBox(width: 8),
          _buildFilterChip(AppLocalizations.of(context).get('income')),
          const SizedBox(width: 8),
          _buildFilterChip(AppLocalizations.of(context).get('expense')),
          const SizedBox(width: 8),
          _buildFilterChip(AppLocalizations.of(context).get('transfer')),
          const SizedBox(width: 8),
          _buildWalletFilterDropdown(),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final localizedLabel = label;
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF28A99E) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          localizedLabel,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }

  Widget _buildWalletFilterDropdown() {
    final appState = Provider.of<AppState>(context, listen: false);
    final wallets = appState.wallets;
    
    // Determine if a specific wallet is selected
    final hasWalletFilter = _selectedWalletFilter != null && _selectedWalletFilter!.isNotEmpty;
    
    return PopupMenuButton<String?>(
      initialValue: _selectedWalletFilter,
      onSelected: (value) {
        setState(() {
          _selectedWalletFilter = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: hasWalletFilter ? const Color(0xFF28A99E) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              Icons.account_balance_wallet,
              size: 14,
              color: hasWalletFilter ? Colors.white : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 4),
            Text(
              AppLocalizations.of(context).get('wallets'),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: hasWalletFilter ? Colors.white : const Color(0xFF6B7280),
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              size: 16,
              color: hasWalletFilter ? Colors.white : const Color(0xFF6B7280),
            ),
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem<String?>(
          value: '',
          child: Text(AppLocalizations.of(context).get('all_wallets')),
        ),
        ...wallets.map((wallet) => PopupMenuItem<String?>(
          value: wallet.id,
          child: Text(wallet.name),
        )),
      ],
    );
  }

  Widget _buildTransactionsList(AppState appState) {
    final localizations = AppLocalizations.of(context);
    var transactions = appState.transactions;
    
    // Apply filters
    final allFilter = localizations.get('all');
    if (_selectedFilter != allFilter) {
      transactions = transactions.where((t) => t.type == _selectedFilter).toList();
    }
    
    if (_selectedWalletFilter != null && _selectedWalletFilter!.isNotEmpty) {
      transactions = transactions.where((t) => t.walletId == _selectedWalletFilter).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      transactions = transactions.where((t) =>
        t.category.toLowerCase().contains(_searchQuery) ||
        t.description.toLowerCase().contains(_searchQuery)
      ).toList();
    }
    
    // Sort by date (newest first)
    transactions.sort((a, b) => b.date.compareTo(a.date));
    
    if (transactions.isEmpty) {
      return _buildEmptyState();
    }
    
    // Group transactions by date sections
    final groupedTransactions = _groupTransactionsByDate(transactions);
    
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 100),
      itemCount: _calculateItemCount(groupedTransactions),
      itemBuilder: (context, index) {
        return _buildGroupedItem(index, groupedTransactions, appState);
      },
    );
  }

  Map<String, List<Transaction>> _groupTransactionsByDate(List<Transaction> transactions) {
    final localizations = AppLocalizations.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekAgo = today.subtract(const Duration(days: 7));
    
    final Map<String, List<Transaction>> grouped = {
      localizations.get('today'): [],
      localizations.get('yesterday'): [],
      localizations.get('this_week'): [],
      localizations.get('earlier'): [],
    };
    
    for (var transaction in transactions) {
      final transactionDate = DateTime(
        transaction.date.year,
        transaction.date.month,
        transaction.date.day,
      );
      
      if (transactionDate == today) {
        grouped[localizations.get('today')]!.add(transaction);
      } else if (transactionDate == yesterday) {
        grouped[localizations.get('yesterday')]!.add(transaction);
      } else if (transactionDate.isAfter(weekAgo) && transactionDate.isBefore(yesterday)) {
        grouped[localizations.get('this_week')]!.add(transaction);
      } else {
        grouped[localizations.get('earlier')]!.add(transaction);
      }
    }
    
    // Remove empty sections
    grouped.removeWhere((key, value) => value.isEmpty);
    
    return grouped;
  }

  int _calculateItemCount(Map<String, List<Transaction>> groupedTransactions) {
    int count = 0;
    for (var entry in groupedTransactions.entries) {
      count += 1; // For the section header
      count += entry.value.length; // For the transactions
    }
    return count;
  }

  Widget _buildGroupedItem(int index, Map<String, List<Transaction>> groupedTransactions, AppState appState) {
    int currentIndex = 0;
    
    for (var entry in groupedTransactions.entries) {
      // Check if this index is the section header
      if (currentIndex == index) {
        return _buildDateSectionHeader(entry.key);
      }
      currentIndex++;
      
      // Check if this index is within the transactions of this section
      final sectionLength = entry.value.length;
      if (index < currentIndex + sectionLength) {
        final transactionIndex = index - currentIndex;
        final transaction = entry.value[transactionIndex];
        return _buildTransactionItem(transaction, appState);
      }
      currentIndex += sectionLength;
    }
    
    return const SizedBox.shrink();
  }

  Widget _buildDateSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF025043),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final localizations = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.receipt_long,
              size: 40,
              color: Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            localizations.get('no_transactions_found'),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${localizations.get('add')} ${localizations.get('add_first_transaction')}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Transaction transaction, AppState appState) {
    final wallet = appState.getWallet(transaction.walletId);
    final walletName = wallet?.name ?? 'Unknown';
    
    IconData icon;
    Color iconBg;
    Color amountColor;
    
    switch (transaction.type) {
      case 'Income':
        icon = Icons.arrow_downward;
        iconBg = const Color(0xFF10B981);
        amountColor = const Color(0xFF10B981); // Green for income
        break;
      case 'Expense':
        icon = Icons.arrow_upward;
        iconBg = const Color(0xFFEF4444);
        amountColor = const Color(0xFFEF4444); // Red for expense
        break;
      case 'Transfer':
        icon = Icons.swap_horiz;
        iconBg = const Color(0xFF8A5A00);
        amountColor = Colors.white; // White for transfer
        break;
      default:
        icon = Icons.receipt;
        iconBg = const Color(0xFF6B7280);
        amountColor = Colors.white;
    }
    
    // Use description as main text if available, otherwise use category
    final mainText = transaction.description.isNotEmpty 
        ? transaction.description 
        : transaction.category;
    
    // If description is used as main text, show category as subtitle
    final subtitleText = transaction.description.isNotEmpty 
        ? transaction.category 
        : walletName;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4FB9AF),
            Color(0xFF059B8C),
            Color(0xFF037C6E),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mainText,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitleText,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.white70,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${transaction.type == 'Expense' ? '-' : '+'} ${NumberFormatter.formatCurrency(transaction.amount)}',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: amountColor,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(transaction.date),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays == 0) {
      return AppLocalizations.of(context).get('today');
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            offset: const Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 'Home', 0),
              _buildNavItem(Icons.account_balance_wallet, 'Wallets', 1),
              _buildNavItem(Icons.receipt_long, 'Transactions', 2),
              _buildNavItem(Icons.pie_chart, 'Budgets', 3),
              _buildNavItem(Icons.bar_chart, 'Analytics', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = index == 2; // Transactions is index 2
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/wallets');
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/budgets');
          } else if (index == 4) {
            Navigator.pushReplacementNamed(context, '/analytics');
          }
        },
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 3,
                width: 30,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF28A99E) : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              Icon(
                icon,
                color: isSelected ? const Color(0xFF28A99E) : Colors.grey[600],
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF28A99E) : Colors.grey[600],
                  fontSize: 9,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuickAddPopup(BuildContext context, {bool showTransfer = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuickAddPopup(showTransfer: showTransfer),
    );
  }
}

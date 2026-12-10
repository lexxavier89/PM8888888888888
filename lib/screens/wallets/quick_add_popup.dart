import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../models/transaction.dart' as model;
import '../../l10n/app_localizations.dart';

class QuickAddPopup extends StatefulWidget {
  final bool showTransfer;
  final String? initialType; // Add this
  
  const QuickAddPopup({super.key, this.showTransfer = true, this.initialType});

  @override
  State<QuickAddPopup> createState() => _QuickAddPopupState();
}

class _QuickAddPopupState extends State<QuickAddPopup> {
  late String transactionType; // Income, Expense, or Transfer
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? selectedCategory;
  String? selectedWalletId;
  String? selectedDestinationWalletId; // For transfers

  final List<String> incomeCategories = [
    'Salary',
    'Allowance',
    'Freelance',
    'Bonus',
    'Gifts',
    'Refunds',
    'Other'
  ];
  final List<String> expenseCategories = [
    'Essential',
    'Transportation', 
    'Food & Dining',
    'Healthcare',
    'Entertainment',
    'Others'
  ];

  @override
  void initState() {
    super.initState();
    transactionType = widget.initialType ?? 'Income'; // Use initialType if provided, otherwise default to Income
  }

  // Build category dropdown items with budgets for expenses
  List<DropdownMenuItem<String>> _buildCategoryItems(String type, AppState appState) {
    if (type == 'Income') {
      // For income, just show standard income categories
      return incomeCategories.map((String category) {
        return DropdownMenuItem<String>(
          value: category,
          child: Text(category),
        );
      }).toList();
    } else {
      // For expense, show budget names first, then separator, then standard categories
      final List<DropdownMenuItem<String>> items = [];
      
      // Add budget categories first
      final budgetNames = appState.budgets.map((b) => b.category).toList();
      if (budgetNames.isNotEmpty) {
        for (var budgetName in budgetNames) {
          items.add(
            DropdownMenuItem<String>(
              value: budgetName,
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    size: 16,
                    color: Color(0xFF2DD4BF),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    budgetName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF025043),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        
        // Add a divider item (disabled)
        items.add(
          const DropdownMenuItem<String>(
            enabled: false,
            value: '__divider__',
            child: Divider(
              color: Color(0xFF6B7280),
              thickness: 1,
            ),
          ),
        );
      }
      
      // Add standard expense categories
      for (var category in expenseCategories) {
        items.add(
          DropdownMenuItem<String>(
            value: category,
            child: Text(category),
          ),
        );
      }
      
      return items;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final wallets = appState.wallets;
    final localizations = AppLocalizations.of(context);
    
    // If no wallets, show message
    if (wallets.isEmpty) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4FB9AF), Color(0xFF025043)],
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 60,
                ),
                const SizedBox(height: 20),
                Text(
                  localizations.get('no_wallets_available'),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  localizations.get('create_wallet_first'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/wallets');
                  },
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        localizations.get('go_to_wallets'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF025043),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4FB9AF), Color(0xFF025043)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with close button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localizations.get('quick_add'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Income/Expense/Transfer Toggle
                      Container(
                        height: 45,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  transactionType = 'Income';
                                  selectedCategory = null;
                                }),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: transactionType == 'Income'
                                        ? const Color(0xFF025043)
                                        : const Color(0xFFD1D5DB),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      localizations.get('income'),
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 13,
                                        color: transactionType == 'Income' ? Colors.white : const Color(0xFF4B5563),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  transactionType = 'Expense';
                                  selectedCategory = null;
                                }),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: transactionType == 'Expense'
                                        ? const Color(0xFF7F1D1D)
                                        : const Color(0xFFD1D5DB),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      localizations.get('expense'),
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 13,
                                        color: transactionType == 'Expense' ? Colors.white : const Color(0xFF4B5563),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (widget.showTransfer)
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    transactionType = 'Transfer';
                                    selectedCategory = null;
                                  }),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: transactionType == 'Transfer'
                                          ? const Color(0xFF8A5A00)
                                          : const Color(0xFFD1D5DB),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        localizations.get('transfer'),
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 13,
                                          color: transactionType == 'Transfer' ? Colors.white : const Color(0xFF4B5563),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Amount Label
                      Text(
                        localizations.get('amount'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Amount Input
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          decoration: InputDecoration(
                            hintText: localizations.get('enter_amount'),
                            hintStyle: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              color: Colors.black45,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category (only for Income/Expense, not Transfer)
                      if (transactionType != 'Transfer') ...[
                        Text(
                          localizations.get('category'),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Category Dropdown
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9D9D9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: selectedCategory,
                              hint: Text(
                                localizations.get('select_category'),
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  color: Colors.black45,
                                ),
                              ),
                              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                              items: _buildCategoryItems(transactionType, appState),
                              onChanged: (String? newValue) {
                                setState(() {
                                  selectedCategory = newValue;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // From Wallet Label (or just "Wallet" for Income/Expense)
                      Text(
                        transactionType == 'Transfer' ? localizations.get('from_wallet') : localizations.get('wallet'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Wallet Dropdown
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: selectedWalletId,
                            hint: Text(
                              localizations.get('select_wallet'),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                color: Colors.black45,
                              ),
                            ),
                            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                            items: wallets.map((wallet) {
                              return DropdownMenuItem<String>(
                                value: wallet.id,
                                child: Text('${wallet.name} (₱${wallet.balance.toStringAsFixed(2)})'),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedWalletId = newValue;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // To Wallet (only for Transfer)
                      if (transactionType == 'Transfer') ...[
                        Text(
                          localizations.get('to_wallet'),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // To Wallet Dropdown
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9D9D9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: selectedDestinationWalletId,
                              hint: Text(
                                localizations.get('select_destination_wallet'),
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  color: Colors.black45,
                                ),
                              ),
                              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                              items: wallets.where((w) => w.id != selectedWalletId).map((wallet) {
                                return DropdownMenuItem<String>(
                                  value: wallet.id,
                                  child: Text('${wallet.name} (₱${wallet.balance.toStringAsFixed(2)})'),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  selectedDestinationWalletId = newValue;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Description Label
                      Text(
                        localizations.get('description'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Description Input
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: _descriptionController,
                          maxLines: 2,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          decoration: InputDecoration(
                            hintText: localizations.get('enter_description'),
                            hintStyle: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14,
                              color: Colors.black45,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Add Button
                      GestureDetector(
                        onTap: () {
                          final appState = Provider.of<AppState>(context, listen: false);
                          final localizations = AppLocalizations.of(context);
                          
                          // Validate inputs
                          if (_amountController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(localizations.get('please_enter_amount'))),
                            );
                            return;
                          }
                          
                          // Category required for Income/Expense only
                          if (transactionType != 'Transfer' && selectedCategory == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(localizations.get('please_select_category'))),
                            );
                            return;
                          }
                          
                          if (selectedWalletId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(localizations.get('please_select_wallet'))),
                            );
                            return;
                          }

                          // For transfers, need destination wallet
                          if (transactionType == 'Transfer' && selectedDestinationWalletId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(localizations.get('please_select_destination'))),
                            );
                            return;
                          }

                          final amount = double.tryParse(_amountController.text);
                          if (amount == null || amount <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(localizations.get('please_enter_valid_amount'))),
                            );
                            return;
                          }

                          final wallet = appState.getWallet(selectedWalletId!);
                          if (wallet == null) return;

                          // Check balance for Expense and Transfer
                          if (transactionType == 'Expense' || transactionType == 'Transfer') {
                            if (amount > wallet.balance) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${localizations.get('insufficient_balance')}! ${wallet.name} has only ₱${wallet.balance.toStringAsFixed(2)}'
                                  ),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 4),
                                ),
                              );
                              return;
                            }
                          }

                          // Create transaction
                          final transaction = model.Transaction(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            type: transactionType,
                            amount: amount,
                            category: transactionType == 'Transfer' ? 'Transfer' : selectedCategory!,
                            walletId: selectedWalletId!,
                            walletName: wallet.name,
                            description: _descriptionController.text.isEmpty 
                                ? 'No description' 
                                : _descriptionController.text,
                            date: DateTime.now(),
                            destinationWalletId: transactionType == 'Transfer' ? selectedDestinationWalletId : null,
                          );

                          // Add transaction
                          appState.addTransaction(transaction);

                          // Show success message
                          String message;
                          if (transactionType == 'Income') {
                            message = localizations.get('income_added');
                          } else if (transactionType == 'Expense') {
                            message = localizations.get('expense_added');
                          } else {
                            message = localizations.get('transfer_completed');
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(message),
                              backgroundColor: const Color(0xFF28A99E),
                            ),
                          );

                          Navigator.pop(context);
                        },
                        child: Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            color: transactionType == 'Expense' 
                                ? const Color(0xFF802025) 
                                : const Color(0xFF025043),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              transactionType == 'Income' 
                                  ? '${localizations.get('add')} ${localizations.get('income')}' 
                                  : transactionType == 'Expense'
                                      ? '${localizations.get('add')} ${localizations.get('expense')}'
                                      : '${localizations.get('add')} ${localizations.get('transfer')}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

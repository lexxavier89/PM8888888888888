import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../models/wallet.dart';
import 'add_wallet_popup.dart';
import 'edit_wallet_popup.dart';
import 'delete_wallet_dialog.dart';
import 'quick_add_popup.dart';
import '../../utils/number_formatter.dart';
import '../../l10n/app_localizations.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  void _showAddWalletPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddWalletPopup(),
    );
  }

  void _showEditWalletPopup(BuildContext context, Wallet wallet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditWalletPopup(wallet: wallet),
    );
  }

  void _showQuickAddPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const QuickAddPopup(showTransfer: false),
    );
  }

  void _showDeleteDialog(BuildContext context, Wallet wallet) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.3),
      builder: (context) => DeleteWalletDialog(wallet: wallet),
    );
  }

  void _showSuccessMessage(BuildContext context, String message) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 10,
        left: (MediaQuery.of(context).size.width - 299) / 2,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 299,
            height: 37,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF4FB9AF), Color(0xFF025043)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                message,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final wallets = appState.wallets;
    final totalBalance = wallets.fold<double>(
        0, (sum, wallet) => sum + wallet.balance);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            children: [
              Container(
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
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(25, 8, 25, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context).get('my_wallets'),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 20,
                                color: Colors.white,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.settings,
                                  color: Colors.white, size: 22),
                              onPressed: () {
                                Navigator.pushNamed(context, '/settings');
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 126,
                          decoration: BoxDecoration(
                              color: const Color(0xFF1E1E1E).withOpacity(0.5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 16,
                                  top: 7,
                                  child: Text(
                                    AppLocalizations.of(context).get('monthly_spending'),
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 16,
                                  top: 27,
                                  child: Text(
                                    '₱${totalBalance.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 42,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 9,
                                  bottom: 11,
                                  child: Text(
                                    '${wallets.length} ${wallets.length == 1 ? AppLocalizations.of(context).get('wallet') : AppLocalizations.of(context).get('wallets')}',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 11,
                                  top: 10,
                                  child: GestureDetector(
                                    onTap: () => _showAddWalletPopup(context),
                                    child: Container(
                                      width: 115,
                                      height: 29,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD9D9D9),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '+ ${AppLocalizations.of(context).get('add_wallet')}',
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 14,
                                            color: Colors.black,
                                          ),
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
              Expanded(
                child: wallets.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 100),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.list,
                                size: 90,
                                color: Colors.black.withOpacity(0.25),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                '${AppLocalizations.of(context).get('no_transactions_found')}\n${AppLocalizations.of(context).get('add_first_transaction')}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                  color: Colors.black.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 4, top: 7, bottom: 10),
                            child: Text(
                              AppLocalizations.of(context).get('wallets'),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 22,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          ...wallets.map((wallet) =>
                              _buildWalletCard(context, wallet, appState)),
                        ],
                      ),
              ),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: GestureDetector(
              onTap: () => _showQuickAddPopup(context),
              child: Container(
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
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildWalletCard(
      BuildContext context, Wallet wallet, AppState appState) {
    // Calculate income and expense for this wallet
    final transactions = appState.transactions.where((t) => t.walletId == wallet.id).toList();
    final income = transactions
        .where((t) => t.type == 'Income')
        .fold(0.0, (sum, t) => sum + t.amount);
    final expense = transactions
        .where((t) => t.type == 'Expense')
        .fold(0.0, (sum, t) => sum + t.amount);
    final transactionCount = transactions.length;
    
    IconData walletIcon;
    switch (wallet.type) {
      case 'Savings':
        walletIcon = Icons.savings_outlined;
        break;
      case 'Cash':
        walletIcon = Icons.money;
        break;
      case 'Credit':
        walletIcon = Icons.credit_card;
        break;
      case 'Investment':
        walletIcon = Icons.trending_up;
        break;
      case 'Check':
        walletIcon = Icons.receipt_long;
        break;
      default:
        walletIcon = Icons.account_balance;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      height: 157,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment(0.99, -0.13),
          end: Alignment(-0.99, 0.13),
          colors: [
            Color(0xFF05998C),
            Color(0xFF048C7F),
            Color(0xFF037C6E),
            Color(0xFF036C5F)
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 22,
            top: 22,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(
                walletIcon,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          Positioned(
            left: 73,
            top: 12,
            child: Text(
              wallet.name,
              style: const TextStyle(
                fontFamily: 'Phetsarath',
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: 74,
            top: 37,
            child: Text(
              wallet.type,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 9,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 82,
            child: Text(
              'Current Balance',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 9,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 92,
            child: Text(
              NumberFormatter.formatCurrency(wallet.balance),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 20,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 90,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '+ ${NumberFormatter.formatCurrency(income)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9,
                    height: 1.5,
                    color: Color(0xFF025043),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '- ${NumberFormatter.formatCurrency(expense)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9,
                    height: 1.5,
                    color: Color(0xFF025043),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            right: 0,
            child: Container(
              height: 25,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0).withOpacity(0.6),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$transactionCount transaction${transactionCount != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 8,
                        color: Colors.black.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      'Starting: ₱${wallet.balance.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 8,
                        color: Colors.black.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 13,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _showEditWalletPopup(context, wallet),
                  child: Container(
                    width: 40,
                    height: 31,
                    color: Colors.transparent,
                    child: Icon(
                      Icons.edit_outlined,
                      color: Colors.white.withOpacity(0.7),
                      size: 20,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _showDeleteDialog(context, wallet),
                  child: Container(
                    width: 40,
                    height: 31,
                    color: Colors.transparent,
                    child: Icon(
                      Icons.delete_outline,
                      color: Colors.white.withOpacity(0.7),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
    final isSelected = index == 1;
    return Expanded(
      child: Builder(
        builder: (context) => GestureDetector(
          onTap: () {
            if (index == 0) {
              Navigator.pushReplacementNamed(context, '/home');
            } else if (index == 2) {
              Navigator.pushReplacementNamed(context, '/transactions');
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
      ),
    );
  }
}

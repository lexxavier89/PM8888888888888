import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/wallet.dart';
import '../models/transaction.dart';
import '../models/budget.dart';
import '../services/database_helper.dart';
import '../services/database_sync_extension.dart';

class AppState extends ChangeNotifier {
  User? _currentUser;
  List<Wallet> _wallets = [];
  List<Transaction> _transactions = [];
  List<Budget> _budgets = [];
  Locale _currentLocale = const Locale('en', '');
  
  final DatabaseHelper _db = DatabaseHelper.instance;

  User? get currentUser => _currentUser;
  set currentUser(User? user) {
    _currentUser = user;
    notifyListeners();
  }
  
  List<Wallet> get wallets => _wallets;
  List<Transaction> get transactions => _transactions;
  List<Budget> get budgets => _budgets;
  Locale get currentLocale => _currentLocale;

  double get totalBalance => _wallets.fold(0, (sum, wallet) => sum + wallet.balance);

  double get monthlyIncome {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.type == 'Income' &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get monthlyExpenses {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.type == 'Expense' &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0, (sum, t) => sum + t.amount);
  }

  Future<User?> signUp(String fullName, String email, String password) async {
    final user = await _db.createUser(fullName, email, password);
    if (user != null) {
      _currentUser = user;
      await _createDefaultWallet();
      await loadUserData();
      notifyListeners();
    }
    return user;
  }

  Future<User?> signIn(String email, String password) async {
    final user = await _db.loginUser(email, password);
    
    if (user != null) {
      _currentUser = user;
      await loadUserData();
      
      if (_wallets.isEmpty) {
        await _createDefaultWallet();
      }
      
      notifyListeners();
    }
    
    return user;
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    if (_currentUser == null) return false;
    
    final userId = int.parse(_currentUser!.id);
    
    // Verify current password
    final isValid = await _db.verifyPassword(userId, currentPassword);
    if (!isValid) return false;
    
    // Update to new password
    await _db.updatePassword(userId, newPassword);
    return true;
  }

  Future<void> setTwoFactorAuth(bool enabled) async {
    if (_currentUser == null) return;
    
    final userId = int.parse(_currentUser!.id);
    await _db.setTwoFactorEnabled(userId, enabled);
    notifyListeners();
  }

  Future<void> setLoginAlert(bool enabled) async {
    if (_currentUser == null) return;
    
    final userId = int.parse(_currentUser!.id);
    await _db.setLoginAlertEnabled(userId, enabled);
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    if (_currentUser == null) return;
    
    final userId = int.parse(_currentUser!.id);
    await _db.setPreferredLanguage(userId, language);
    
    _currentLocale = switch (language) {
      'Filipino' => const Locale('fil', ''),
      'Simplified Chinese' => const Locale('zh', ''),
      '日本語' => const Locale('ja', ''),
      '한국어' => const Locale('ko', ''),
      _ => const Locale('en', ''),
    };
    
    notifyListeners();
  }

  Future<String> getLanguage() async {
    if (_currentUser == null) return 'English';
    
    final userId = int.parse(_currentUser!.id);
    final language = await _db.getPreferredLanguage(userId);
    
    _currentLocale = switch (language) {
      'Filipino' => const Locale('fil', ''),
      'Simplified Chinese' => const Locale('zh', ''),
      '日本語' => const Locale('ja', ''),
      '한국어' => const Locale('ko', ''),
      _ => const Locale('en', ''),
    };
    
    return language;
  }

  Future<void> _createDefaultWallet() async {
    if (_currentUser == null) return;
    
    final walletId = await _db.createWallet(
      int.parse(_currentUser!.id),
      'Main Wallet',
      'Cash',
      0.0,
    );
    
    _wallets.add(Wallet(
      id: walletId.toString(),
      name: 'Main Wallet',
      type: 'Cash',
      description: 'Default wallet',
      balance: 0.0,
    ));
  }

  Future<void> loadUserData() async {
    if (_currentUser == null) return;
    
    final userId = int.parse(_currentUser!.id);
    _wallets = await _db.getWallets(userId);
    _transactions = await _db.getTransactions(userId);
    _budgets = await _db.getBudgets(userId);
    
    final updatedBudgets = <Budget>[];
    for (var budget in _budgets) {
      final spent = _transactions
          .where((t) => t.type == 'Expense' && t.category == budget.category)
          .fold(0.0, (sum, t) => sum + t.amount);
      updatedBudgets.add(budget.copyWith(spent: spent));
    }
    _budgets = updatedBudgets;
    
    notifyListeners();
  }

  void signOut() {
    _currentUser = null;
    _wallets = [];
    _transactions = [];
    _budgets = [];
    notifyListeners();
  }

  Future<void> updateUserInfo(String fullName, String email, {String? phoneNumber, String? about}) async {
    if (_currentUser == null) return;
    
    await _db.updateUser(
      int.parse(_currentUser!.id),
      fullName,
      email,
      phoneNumber: phoneNumber,
      about: about,
    );
    
    _currentUser = _currentUser!.copyWith(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      about: about,
    );
    
    notifyListeners();
  }

  Future<void> addWallet(Wallet wallet) async {
    if (_currentUser == null) return;
    
    final walletId = await _db.createWallet(
      int.parse(_currentUser!.id),
      wallet.name,
      wallet.type,
      wallet.balance,
    );
    
    _wallets.add(wallet.copyWith(id: walletId.toString()));
    notifyListeners();
  }

  Future<void> updateWallet(Wallet wallet) async {
    await _db.updateWallet(
      int.parse(wallet.id),
      wallet.name,
      wallet.type,
      wallet.balance,
    );
    
    final index = _wallets.indexWhere((w) => w.id == wallet.id);
    if (index != -1) {
      _wallets[index] = wallet;
      notifyListeners();
    }
  }

  Future<void> deleteWallet(String id) async {
    await _db.deleteWallet(int.parse(id));
    _wallets.removeWhere((w) => w.id == id);
    notifyListeners();
  }

  Wallet? getWallet(String id) {
    try {
      return _wallets.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    if (_currentUser == null) return;
    
    final transactionId = await _db.createTransaction(
      int.parse(_currentUser!.id),
      int.parse(transaction.walletId),
      transaction.type,
      transaction.category,
      transaction.amount,
      transaction.description,
      transaction.destinationWalletId != null
          ? int.parse(transaction.destinationWalletId!)
          : null,
    );
    
    _transactions.add(transaction.copyWith(id: transactionId.toString()));
    
    if (transaction.type == 'Income') {
      final wallet = getWallet(transaction.walletId);
      if (wallet != null) {
        final newBalance = wallet.balance + transaction.amount;
        await _db.updateWalletBalance(int.parse(wallet.id), newBalance);
        await updateWallet(wallet.copyWith(balance: newBalance));
      }
    } else if (transaction.type == 'Expense') {
      final wallet = getWallet(transaction.walletId);
      if (wallet != null) {
        final newBalance = wallet.balance - transaction.amount;
        await _db.updateWalletBalance(int.parse(wallet.id), newBalance);
        await updateWallet(wallet.copyWith(balance: newBalance));
      }
      
      final budget = _budgets.firstWhere(
        (b) => b.category == transaction.category,
        orElse: () => Budget(id: '', category: '', limit: 0, period: ''),
      );
      if (budget.id.isNotEmpty) {
        final updatedBudget = budget.copyWith(spent: budget.spent + transaction.amount);
        final index = _budgets.indexWhere((b) => b.id == budget.id);
        if (index != -1) {
          _budgets[index] = updatedBudget;
        }
      }
    } else if (transaction.type == 'Transfer') {
      final sourceWallet = getWallet(transaction.walletId);
      final destWallet = getWallet(transaction.destinationWalletId!);
      if (sourceWallet != null && destWallet != null) {
        final sourceBalance = sourceWallet.balance - transaction.amount;
        final destBalance = destWallet.balance + transaction.amount;
        
        await _db.updateWalletBalance(int.parse(sourceWallet.id), sourceBalance);
        await _db.updateWalletBalance(int.parse(destWallet.id), destBalance);
        
        await updateWallet(sourceWallet.copyWith(balance: sourceBalance));
        await updateWallet(destWallet.copyWith(balance: destBalance));
      }
    }
    
    notifyListeners();
  }

  List<Transaction> getRecentTransactions({int limit = 5}) {
    final sorted = List<Transaction>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList();
  }

  Future<void> addBudget(Budget budget) async {
    if (_currentUser == null) return;
    
    final now = DateTime.now();
    final month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    
    final budgetId = await _db.createBudget(
      int.parse(_currentUser!.id),
      budget.category,
      budget.limit,
      budget.period,
      month,
    );
    
    _budgets.add(budget.copyWith(id: budgetId.toString()));
    notifyListeners();
  }

  Future<void> updateBudget(Budget budget) async {
    await _db.updateBudget(
      int.parse(budget.id),
      budget.category,
      budget.limit,
      budget.period,
    );
    
    final index = _budgets.indexWhere((b) => b.id == budget.id);
    if (index != -1) {
      _budgets[index] = budget;
      notifyListeners();
    }
  }

  Future<void> deleteBudget(String id) async {
    await _db.deleteBudget(int.parse(id));
    _budgets.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  double get totalBudgetLimit => _budgets.fold(0, (sum, b) => sum + b.limit);
  double get totalBudgetSpent => _budgets.fold(0, (sum, b) => sum + b.spent);

  Future<void> clearAllData() async {
    if (_currentUser == null) return;
    
    final userId = int.parse(_currentUser!.id);
    
    // Delete from local database
    final db = await _db.database;
    await db.delete('wallets', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('transactions', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('budgets', where: 'user_id = ?', whereArgs: [userId]);
    
    // Clear in-memory data
    _wallets = [];
    _transactions = [];
    _budgets = [];
    notifyListeners();
  }

  // Expose database helper for manual import/export
  Future<DatabaseHelper> getDatabase() async {
    return _db;
  }
}

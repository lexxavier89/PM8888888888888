import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user.dart';
import '../models/wallet.dart';
import '../models/transaction.dart' as model;
import '../models/budget.dart';
import 'firestore_service.dart';
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('stash.db');
    return _database!;
  }
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE users ADD COLUMN two_factor_enabled INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE users ADD COLUMN login_alert_enabled INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE users ADD COLUMN preferred_language TEXT DEFAULT "English"');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE users ADD COLUMN offline_pin_hash TEXT DEFAULT NULL');
      await db.execute('ALTER TABLE users ADD COLUMN last_login_at TEXT DEFAULT NULL');
    }
  }
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT,
        phone_number TEXT,
        about TEXT,
        email_verified INTEGER DEFAULT 0,
        auth_provider TEXT DEFAULT 'email',
        two_factor_enabled INTEGER DEFAULT 0,
        login_alert_enabled INTEGER DEFAULT 0,
        preferred_language TEXT DEFAULT 'English',
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    await db.execute('''
      CREATE TABLE otp_codes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        otp_code TEXT NOT NULL,
        expires_at TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    await db.execute('''
      CREATE TABLE wallets (
        wallet_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        wallet_name TEXT NOT NULL,
        wallet_type TEXT NOT NULL,
        balance REAL DEFAULT 0,
        currency TEXT DEFAULT 'PHP',
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE transactions (
        transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        wallet_id INTEGER NOT NULL,
        transaction_type TEXT NOT NULL CHECK (transaction_type IN ('income', 'expense', 'transfer')),
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        destination_wallet_id INTEGER,
        transaction_date TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
        FOREIGN KEY (wallet_id) REFERENCES wallets(wallet_id) ON DELETE CASCADE,
        FOREIGN KEY (destination_wallet_id) REFERENCES wallets(wallet_id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE budgets (
        budget_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        category TEXT NOT NULL,
        limit_amount REAL NOT NULL,
        period TEXT NOT NULL,
        month TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
        UNIQUE (user_id, category, month)
      )
    ''');
  }
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('users');
    await db.delete('otp_codes');
    await db.delete('wallets');
    await db.delete('transactions');
    await db.delete('budgets');
  }
  String _hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();
  Future<User?> createUser(String fullName, String email, String password) async {
    final db = await database;
    try {
      final id = await db.insert('users', {
        'full_name': fullName,
        'email': email,
        'password_hash': _hashPassword(password),
        'email_verified': 0,
        'auth_provider': 'email',
      });
      return User(
        id: id.toString(),
        fullName: fullName,
        email: email,
        phoneNumber: null,
        about: null,
      );
    } catch (e) {
      return null;
    }
  }
  Future<User?> loginUser(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email, _hashPassword(password)],
    );
    if (maps.isEmpty) return null;
    final user = maps.first;
    return User(
      id: user['user_id'].toString(),
      fullName: user['full_name'] as String,
      email: user['email'] as String,
      phoneNumber: user['phone_number'] as String?,
      about: user['about'] as String?,
    );
  }
  Future<bool> checkUserExists(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return maps.isNotEmpty;
  }
  Future<void> resetPassword(String email, String newPassword) async {
    final db = await database;
    await db.update(
      'users',
      {'password_hash': _hashPassword(newPassword)},
      where: 'email = ?',
      whereArgs: [email],
    );
  }
  Future<void> storeOtpCode(String email, String otpCode) async {
    final db = await database;
    final expiresAt = DateTime.now().add(const Duration(minutes: 10)).toIso8601String();
    await db.insert('otp_codes', {
      'email': email,
      'otp_code': otpCode,
      'expires_at': expiresAt,
    });
  }
  Future<User?> googleSignIn(String email, String fullName) async {
    final db = await database;
    final existingUser = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (existingUser.isNotEmpty) {
      await db.update(
        'users',
        {
          'auth_provider': 'email,google',
          'email_verified': 1,
          'two_factor_enabled': 0,
        },
        where: 'email = ?',
        whereArgs: [email],
      );
      final user = existingUser.first;
      return User(
        id: user['user_id'].toString(),
        fullName: user['full_name'] as String,
        email: user['email'] as String,
        phoneNumber: user['phone_number'] as String?,
        about: user['about'] as String?,
      );
    } else {
      print('DEBUG: New Google user, creating account');
      try {
        final id = await db.insert('users', {
          'full_name': fullName,
          'email': email,
          'password_hash': null, // No password for Google sign-in
          'email_verified': 1, // Google emails are pre-verified
          'auth_provider': 'google',
          'two_factor_enabled': 0, // Disable 2FA for Google sign-in users
        });
        print('DEBUG: Google user created with ID: $id');
        return User(
          id: id.toString(),
          fullName: fullName,
          email: email,
          phoneNumber: null,
          about: null,
        );
      } catch (e) {
        print('DEBUG: Google user creation failed: $e');
        return null;
      }
    }
  }
  Future<bool> userExistsByEmail(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }
  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isEmpty) return null;
    final user = maps.first;
    return User(
      id: user['user_id'].toString(),
      fullName: user['full_name'] as String,
      email: user['email'] as String,
      phoneNumber: user['phone_number'] as String?,
      about: user['about'] as String?,
    );
  }
  Future<void> updateUser(int userId, String fullName, String email, {String? phoneNumber, String? about}) async {
    final db = await database;
    await db.update(
      'users',
      {
        'full_name': fullName,
        'email': email,
        'phone_number': ?phoneNumber,
        'about': ?about,
      },
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
  Future<void> storeOTP(String email, String otp) async {
    final db = await database;
    final expiresAt = DateTime.now().add(const Duration(minutes: 10)).toIso8601String();
    await db.delete('otp_codes', where: 'email = ?', whereArgs: [email]);
    await db.insert('otp_codes', {
      'email': email,
      'otp_code': otp,
      'expires_at': expiresAt,
    });
  }
  Future<bool> verifyOTP(String email, String otp) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final result = await db.query(
      'otp_codes',
      where: 'email = ? AND otp_code = ? AND expires_at > ?',
      whereArgs: [email, otp, now],
    );
    if (result.isNotEmpty) {
      await db.delete('otp_codes', where: 'email = ?', whereArgs: [email]);
      return true;
    }
    return false;
  }
  Future<void> markEmailVerified(String email) async {
    final db = await database;
    await db.update(
      'users',
      {'email_verified': 1},
      where: 'email = ?',
      whereArgs: [email],
    );
  }
  Future<int> createWallet(int userId, String name, String type, double balance) async {
    final db = await database;
    final walletId = await db.insert('wallets', {
      'user_id': userId,
      'wallet_name': name,
      'wallet_type': type,
      'balance': balance,
      'currency': 'PHP',
    });
    return walletId;
  }
  Future<List<Wallet>> getWallets(int userId) async {
    final db = await database;
    final maps = await db.query(
      'wallets',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return maps.map((map) => Wallet(
      id: map['wallet_id'].toString(),
      name: map['wallet_name'] as String,
      type: map['wallet_type'] as String,
      description: '',
      balance: map['balance'] as double,
    )).toList();
  }
  Future<void> updateWallet(int walletId, String name, String type, double balance) async {
    final db = await database;
    await db.update(
      'wallets',
      {
        'wallet_name': name,
        'wallet_type': type,
        'balance': balance,
      },
      where: 'wallet_id = ?',
      whereArgs: [walletId],
    );
    try {
      final walletMap = await db.query('wallets', where: 'wallet_id = ?', whereArgs: [walletId]);
      if (walletMap.isNotEmpty) {
        final userId = walletMap.first['user_id'] as int;
        final wallet = Wallet(
          id: walletId.toString(),
          name: name,
          type: type,
          balance: balance,
          description: walletMap.first['description'] as String? ?? '',
        );
      }
    } catch (e) {
      print('DEBUG: Firebase sync failed for wallet update: $e');
    }
  }
  Future<void> deleteWallet(int walletId) async {
    final db = await database;
    final walletMap = await db.query('wallets', where: 'wallet_id = ?', whereArgs: [walletId]);
    await db.delete(
      'wallets',
      where: 'wallet_id = ?',
      whereArgs: [walletId],
    );
    if (walletMap.isNotEmpty) {
      try {
        final userId = walletMap.first['user_id'] as int;
      } catch (e) {
        print('DEBUG: Firebase delete failed for wallet: $e');
      }
    }
  }
  Future<void> updateWalletBalance(int walletId, double newBalance) async {
    final db = await database;
    await db.update(
      'wallets',
      {'balance': newBalance},
      where: 'wallet_id = ?',
      whereArgs: [walletId],
    );
    try {
      final walletMap = await db.query('wallets', where: 'wallet_id = ?', whereArgs: [walletId]);
      if (walletMap.isNotEmpty) {
        final userId = walletMap.first['user_id'] as int;
        final wallet = Wallet(
          id: walletId.toString(),
          name: walletMap.first['wallet_name'] as String,
          type: walletMap.first['wallet_type'] as String,
          balance: newBalance,
          description: walletMap.first['description'] as String? ?? '',
        );
        print('DEBUG: Synced updated wallet balance to Firebase: $newBalance');
      }
    } catch (e) {
      print('DEBUG: Failed to sync wallet balance to Firebase: $e');
    }
  }
  Future<int> createTransaction(
    int userId,
    int walletId,
    String type,
    String category,
    double amount,
    String description,
    int? destinationWalletId,
  ) async {
    final db = await database;
    final transactionId = await db.insert('transactions', {
      'user_id': userId,
      'wallet_id': walletId,
      'transaction_type': type.toLowerCase(),
      'category': category,
      'amount': amount,
      'description': description,
      'destination_wallet_id': destinationWalletId,
      'transaction_date': DateTime.now().toIso8601String(),
    });
    return transactionId;
  }
  Future<List<model.Transaction>> getTransactions(int userId) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'transaction_date DESC',
    );
    final wallets = await getWallets(userId);
    return maps.map((map) {
      final wallet = wallets.firstWhere(
        (w) => w.id == map['wallet_id'].toString(),
        orElse: () => Wallet(id: '', name: 'Unknown', type: 'Cash', description: '', balance: 0),
      );
      return model.Transaction(
        id: map['transaction_id'].toString(),
        type: (map['transaction_type'] as String).substring(0, 1).toUpperCase() + 
              (map['transaction_type'] as String).substring(1),
        amount: map['amount'] as double,
        category: map['category'] as String,
        walletId: map['wallet_id'].toString(),
        walletName: wallet.name,
        description: map['description'] as String? ?? '',
        date: DateTime.parse(map['transaction_date'] as String),
        destinationWalletId: map['destination_wallet_id']?.toString(),
      );
    }).toList();
  }
  Future<int> createBudget(
    int userId,
    String category,
    double limitAmount,
    String period,
    String month,
  ) async {
    final db = await database;
    final budgetId = await db.insert('budgets', {
      'user_id': userId,
      'category': category,
      'limit_amount': limitAmount,
      'period': period,
      'month': month,
    });
    try {
      final budget = Budget(
        id: budgetId.toString(),
        category: category,
        limit: limitAmount,
        period: period,
        spent: 0.0,
      );
    } catch (e) {
      print('DEBUG: Firebase sync failed for budget: $e');
    }
    return budgetId;
  }
  Future<List<Budget>> getBudgets(int userId) async {
    final db = await database;
    final maps = await db.query(
      'budgets',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return maps.map((map) => Budget(
      id: map['budget_id'].toString(),
      category: map['category'] as String,
      limit: map['limit_amount'] as double,
      spent: 0,
      period: map['period'] as String,
    )).toList();
  }
  Future<void> updateBudget(int budgetId, String category, double limitAmount, String period) async {
    final db = await database;
    await db.update(
      'budgets',
      {
        'category': category,
        'limit_amount': limitAmount,
        'period': period,
      },
      where: 'budget_id = ?',
      whereArgs: [budgetId],
    );
    try {
      final budgetMap = await db.query('budgets', where: 'budget_id = ?', whereArgs: [budgetId]);
      if (budgetMap.isNotEmpty) {
        final userId = budgetMap.first['user_id'] as int;
        final budget = Budget(
          id: budgetId.toString(),
          category: category,
          limit: limitAmount,
          period: period,
          spent: 0.0,
        );
      }
    } catch (e) {
      print('DEBUG: Firebase sync failed for budget update: $e');
    }
  }
  Future<void> deleteBudget(int budgetId) async {
    final db = await database;
    final budgetMap = await db.query('budgets', where: 'budget_id = ?', whereArgs: [budgetId]);
    await db.delete(
      'budgets',
      where: 'budget_id = ?',
      whereArgs: [budgetId],
    );
    if (budgetMap.isNotEmpty) {
      try {
        final userId = budgetMap.first['user_id'] as int;
      } catch (e) {
        print('DEBUG: Firebase delete failed for budget: $e');
      }
    }
  }
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
  Future<bool> verifyPassword(int userId, String password) async {
    final db = await database;
    final passwordHash = _hashPassword(password);
    final result = await db.query(
      'users',
      where: 'user_id = ? AND password_hash = ?',
      whereArgs: [userId, passwordHash],
    );
    return result.isNotEmpty;
  }
  Future<void> updatePassword(int userId, String newPassword) async {
    final db = await database;
    final passwordHash = _hashPassword(newPassword);
    await db.update(
      'users',
      {'password_hash': passwordHash},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
  Future<void> setTwoFactorEnabled(int userId, bool enabled) async {
    final db = await database;
    await db.update(
      'users',
      {'two_factor_enabled': enabled ? 1 : 0},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
  Future<bool> isTwoFactorEnabled(String email) async {
    final db = await database;
    print('DEBUG DB: Checking 2FA for email: $email');
    try {
      final result = await db.query(
        'users',
        columns: ['two_factor_enabled'],
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );
      print('DEBUG DB: Query result: $result');
      if (result.isEmpty) {
        print('DEBUG DB: No user found');
        return false;
      }
      final enabled = result.first['two_factor_enabled'] == 1;
      print('DEBUG DB: 2FA enabled: $enabled');
      return enabled;
    } catch (e) {
      print('DEBUG DB: Error checking 2FA (column might not exist): $e');
      try {
        await db.execute('ALTER TABLE users ADD COLUMN two_factor_enabled INTEGER DEFAULT 0');
        print('DEBUG DB: Added two_factor_enabled column');
        return false;
      } catch (alterError) {
        print('DEBUG DB: Failed to add column: $alterError');
        return false;
      }
    }
  }
  Future<void> setLoginAlertEnabled(int userId, bool enabled) async {
    final db = await database;
    await db.update(
      'users',
      {'login_alert_enabled': enabled ? 1 : 0},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
  Future<bool> isLoginAlertEnabled(String email) async {
    final db = await database;
    try {
      final result = await db.query(
        'users',
        columns: ['login_alert_enabled'],
        where: 'email = ?',
        whereArgs: [email],
      );
      if (result.isEmpty) return false;
      return result.first['login_alert_enabled'] == 1;
    } catch (e) {
      print('DEBUG DB: login_alert_enabled column missing, adding it: $e');
      try {
        await db.execute('ALTER TABLE users ADD COLUMN login_alert_enabled INTEGER DEFAULT 0');
        return false;
      } catch (alterError) {
        return false;
      }
    }
  }
  Future<void> setPreferredLanguage(int userId, String language) async {
    final db = await database;
    await db.update(
      'users',
      {'preferred_language': language},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
  Future<String> getPreferredLanguage(int userId) async {
    final db = await database;
    final result = await db.query(
      'users',
      columns: ['preferred_language'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (result.isEmpty) return 'English';
    return result.first['preferred_language'] as String? ?? 'English';
  }

  Future<void> setPinHash(int userId, String pin) async {
    final db = await database;
    final pinHash = _hashPassword(pin);
    await db.update('users', {'offline_pin_hash': pinHash}, where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<bool> verifyPin(int userId, String pin) async {
    final db = await database;
    final pinHash = _hashPassword(pin);
    final result = await db.query('users', columns: ['offline_pin_hash'], where: 'user_id = ? AND offline_pin_hash = ?', whereArgs: [userId, pinHash]);
    return result.isNotEmpty;
  }

  Future<bool> hasPinSet(int userId) async {
    final db = await database;
    final result = await db.query('users', columns: ['offline_pin_hash'], where: 'user_id = ?', whereArgs: [userId]);
    if (result.isEmpty) return false;
    return result.first['offline_pin_hash'] != null;
  }

  Future<bool> hasPinSetByEmail(String email) async {
    final db = await database;
    final result = await db.query('users', columns: ['offline_pin_hash'], where: 'email = ?', whereArgs: [email]);
    if (result.isEmpty) return false;
    return result.first['offline_pin_hash'] != null;
  }

  Future<User?> loginWithPin(String email, String pin) async {
    final db = await database;
    final pinHash = _hashPassword(pin);
    final maps = await db.query('users', where: 'email = ? AND offline_pin_hash = ?', whereArgs: [email, pinHash]);
    if (maps.isEmpty) return null;
    final user = maps.first;
    await db.update('users', {'last_login_at': DateTime.now().toIso8601String()}, where: 'user_id = ?', whereArgs: [user['user_id']]);
    return User(id: user['user_id'].toString(), fullName: user['full_name'] as String, email: user['email'] as String, phoneNumber: user['phone_number'] as String?, about: user['about'] as String?);
  }

  Future<void> updateLastLogin(int userId) async {
    final db = await database;
    await db.update('users', {'last_login_at': DateTime.now().toIso8601String()}, where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<bool> hasPasswordSet(String email) async {
    final db = await database;
    final result = await db.query('users', columns: ['password_hash'], where: 'email = ?', whereArgs: [email]);
    if (result.isEmpty) return false;
    return result.first['password_hash'] != null;
  }

  Future<void> setPasswordForGoogleUser(String email, String password) async {
    final db = await database;
    final passwordHash = _hashPassword(password);
    final user = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (user.isNotEmpty) {
      final currentProvider = user.first['auth_provider'] as String;
      String newProvider = currentProvider;
      if (currentProvider == 'google') { newProvider = 'email,google'; } 
      else if (!currentProvider.contains('email')) { newProvider = 'email,$currentProvider'; }
      await db.update('users', {'password_hash': passwordHash, 'auth_provider': newProvider}, where: 'email = ?', whereArgs: [email]);
    }
  }
}

  Future<void> setPinHash(int userId, String pin) async {
    final db = await database;
    final pinHash = _hashPassword(pin);
    await db.update('users', {'offline_pin_hash': pinHash}, where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<bool> verifyPin(int userId, String pin) async {
    final db = await database;
    final pinHash = _hashPassword(pin);
    final result = await db.query('users', columns: ['offline_pin_hash'], where: 'user_id = ? AND offline_pin_hash = ?', whereArgs: [userId, pinHash]);
    return result.isNotEmpty;
  }

  Future<bool> hasPinSet(int userId) async {
    final db = await database;
    final result = await db.query('users', columns: ['offline_pin_hash'], where: 'user_id = ?', whereArgs: [userId]);
    if (result.isEmpty) return false;
    return result.first['offline_pin_hash'] != null;
  }

  Future<bool> hasPinSetByEmail(String email) async {
    final db = await database;
    final result = await db.query('users', columns: ['offline_pin_hash'], where: 'email = ?', whereArgs: [email]);
    if (result.isEmpty) return false;
    return result.first['offline_pin_hash'] != null;
  }

  Future<User?> loginWithPin(String email, String pin) async {
    final db = await database;
    final pinHash = _hashPassword(pin);
    final maps = await db.query('users', where: 'email = ? AND offline_pin_hash = ?', whereArgs: [email, pinHash]);
    if (maps.isEmpty) return null;
    final user = maps.first;
    await db.update('users', {'last_login_at': DateTime.now().toIso8601String()}, where: 'user_id = ?', whereArgs: [user['user_id']]);
    return User(id: user['user_id'].toString(), fullName: user['full_name'] as String, email: user['email'] as String, phoneNumber: user['phone_number'] as String?, about: user['about'] as String?);
  }

  Future<void> updateLastLogin(int userId) async {
    final db = await database;
    await db.update('users', {'last_login_at': DateTime.now().toIso8601String()}, where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<bool> hasPasswordSet(String email) async {
    final db = await database;
    final result = await db.query('users', columns: ['password_hash'], where: 'email = ?', whereArgs: [email]);
    if (result.isEmpty) return false;
    return result.first['password_hash'] != null;
  }

  Future<void> setPasswordForGoogleUser(String email, String password) async {
    final db = await database;
    final passwordHash = _hashPassword(password);
    final user = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (user.isNotEmpty) {
      final currentProvider = user.first['auth_provider'] as String;
      String newProvider = currentProvider;
      if (currentProvider == 'google') { 
        newProvider = 'email,google'; 
      } else if (!currentProvider.contains('email')) { 
        newProvider = 'email,$currentProvider'; 
      }
      await db.update('users', {'password_hash': passwordHash, 'auth_provider': newProvider}, where: 'email = ?', whereArgs: [email]);
    }
  }

import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'firestore_service.dart';

extension DatabaseSync on DatabaseHelper {
  Future<void> syncFromFirebase(int userId) async {
    final db = await database;
    
    // ========== PHASE 1: Fetch existing local data for mapping ==========
    final existingWallets = await db.query(
      'wallets',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    
    // Create a map: wallet_name+type -> wallet_id for quick lookup
    final walletNameToId = <String, int>{};
    for (var w in existingWallets) {
      final key = '${w['wallet_name']}_${w['wallet_type']}';
      walletNameToId[key] = w['wallet_id'] as int;
    }
    
    // ========== PHASE 2: Sync Wallets from Firestore ==========
    final firebaseWallets = await FirestoreService.instance.getWallets(userId.toString());
    
    for (var wallet in firebaseWallets) {
      final key = '${wallet.name}_${wallet.type}';
      
      final walletData = {
        'user_id': userId,
        'wallet_name': wallet.name,
        'wallet_type': wallet.type,
        'balance': wallet.balance,
        'currency': 'PHP', // Default - Firestore doesn't store currency yet
        // ❌ REMOVED: 'description' - column doesn't exist in SQLite schema
      };
      
      if (walletNameToId.containsKey(key)) {
        // Update existing wallet
        await db.update(
          'wallets',
          walletData,
          where: 'wallet_id = ?',
          whereArgs: [walletNameToId[key]],
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } else {
        // Insert new wallet and store the generated ID
        final newWalletId = await db.insert(
          'wallets',
          walletData,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        walletNameToId[key] = newWalletId;
      }
    }
    
    // ========== PHASE 3: Sync Transactions from Firestore ==========
    final firebaseTransactions = await FirestoreService.instance.getTransactions(userId.toString());
    
    for (var transaction in firebaseTransactions) {
      // Map Firestore wallet_name to SQLite wallet_id
      // Look up by wallet_name (prefix match since we don't have exact type)
      int? sqliteWalletId;
      for (var entry in walletNameToId.entries) {
        if (entry.key.startsWith(transaction.walletName)) {
          sqliteWalletId = entry.value;
          break;
        }
      }
      
      if (sqliteWalletId == null) {
        // Wallet doesn't exist locally - skip this transaction
        // ignore: avoid_print
        print('WARNING: Transaction references unknown wallet "${transaction.walletName}" - skipping');
        continue;
      }
      
      // Handle destination wallet ID for transfers
      int? sqliteDestinationWalletId;
      if (transaction.destinationWalletId != null) {
        // Try to parse Firestore destination ID as integer
        // If it fails, we can't map it properly
        sqliteDestinationWalletId = int.tryParse(transaction.destinationWalletId!);
      }
      
      final transactionData = {
        'user_id': userId,
        'wallet_id': sqliteWalletId,
        'transaction_type': transaction.type.toLowerCase(), // ✅ FIX: Convert "Income" -> "income"
        'category': transaction.category,
        'amount': transaction.amount,
        'description': transaction.description,
        'destination_wallet_id': sqliteDestinationWalletId,
        'transaction_date': transaction.date.toIso8601String(), // ✅ Already ISO-8601
      };
      
      // Insert with REPLACE to handle duplicates
      // Note: Since we don't specify transaction_id, SQLite will auto-generate
      await db.insert(
        'transactions',
        transactionData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    
    // ========== PHASE 4: Sync Budgets from Firestore ==========
    final firebaseBudgets = await FirestoreService.instance.getBudgets(userId.toString());
    
    for (var budget in firebaseBudgets) {
      final budgetData = {
        'user_id': userId,
        'category': budget.category,
        'limit_amount': budget.limit,
        'period': budget.period,
        'month': DateTime.now().toString().substring(0, 7), // Current month YYYY-MM
      };
      
      // Use INSERT OR REPLACE based on UNIQUE constraint (user_id, category, month)
      await db.insert(
        'budgets',
        budgetData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}

import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'firestore_service.dart';

extension DatabaseSync on DatabaseHelper {
  Future<void> syncFromFirebase(int userId) async {
    final db = await database;
    
    final existingWallets = await db.query(
      'wallets',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    
    final walletNameToId = <String, int>{};
    for (var w in existingWallets) {
      final key = '${w['wallet_name']}_${w['wallet_type']}';
      walletNameToId[key] = w['wallet_id'] as int;
    }
    
    final firebaseWallets = await FirestoreService.instance.getWallets(userId.toString());
    
    for (var wallet in firebaseWallets) {
      final key = '${wallet.name}_${wallet.type}';
      
      final walletData = {
        'user_id': userId,
        'wallet_name': wallet.name,
        'wallet_type': wallet.type,
        'balance': wallet.balance,
        'currency': 'PHP',
      };
      
      if (walletNameToId.containsKey(key)) {
        await db.update(
          'wallets',
          walletData,
          where: 'wallet_id = ?',
          whereArgs: [walletNameToId[key]],
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } else {
        final newWalletId = await db.insert(
          'wallets',
          walletData,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        walletNameToId[key] = newWalletId;
      }
    }
    
    final firebaseTransactions = await FirestoreService.instance.getTransactions(userId.toString());
    
    for (var transaction in firebaseTransactions) {
      int? sqliteWalletId;
      for (var entry in walletNameToId.entries) {
        if (entry.key.startsWith(transaction.walletName)) {
          sqliteWalletId = entry.value;
          break;
        }
      }
      
      if (sqliteWalletId == null) {
        continue;
      }
      
      int? sqliteDestinationWalletId;
      if (transaction.destinationWalletId != null) {
        sqliteDestinationWalletId = int.tryParse(transaction.destinationWalletId!);
      }
      
      final transactionData = {
        'user_id': userId,
        'wallet_id': sqliteWalletId,
        'transaction_type': transaction.type.toLowerCase(),
        'category': transaction.category,
        'amount': transaction.amount,
        'description': transaction.description,
        'destination_wallet_id': sqliteDestinationWalletId,
        'transaction_date': transaction.date.toIso8601String(),
      };
      
      await db.insert(
        'transactions',
        transactionData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    
    final firebaseBudgets = await FirestoreService.instance.getBudgets(userId.toString());
    
    for (var budget in firebaseBudgets) {
      final budgetData = {
        'user_id': userId,
        'category': budget.category,
        'limit_amount': budget.limit,
        'period': budget.period,
        'month': DateTime.now().toString().substring(0, 7),
      };
      
      await db.insert(
        'budgets',
        budgetData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}

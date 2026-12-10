import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import 'firestore_service.dart';

extension DatabaseSync on DatabaseHelper {
  Future<void> syncFromFirebase(int userId) async {
    final db = await database;
    
    final batch = db.batch();
    
    final firebaseWallets = await FirestoreService.instance.getWallets(userId.toString());
    for (var wallet in firebaseWallets) {
      batch.insert('wallets', {
        'wallet_id': wallet.id,
        'user_id': userId,
        'wallet_name': wallet.name,
        'wallet_type': wallet.type,
        'balance': wallet.balance,
        'description': wallet.description,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    
    final firebaseTransactions = await FirestoreService.instance.getTransactions(userId.toString());
    for (var transaction in firebaseTransactions) {
      batch.insert('transactions', {
        'transaction_id': transaction.id,
        'user_id': userId,
        'wallet_id': transaction.walletId,
        'transaction_type': transaction.type,
        'category': transaction.category,
        'amount': transaction.amount,
        'description': transaction.description,
        'destination_wallet_id': transaction.destinationWalletId,
        'transaction_date': transaction.date.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    
    final firebaseBudgets = await FirestoreService.instance.getBudgets(userId.toString());
    for (var budget in firebaseBudgets) {
      batch.insert('budgets', {
        'budget_id': budget.id,
        'user_id': userId,
        'category': budget.category,
        'limit_amount': budget.limit,
        'period': budget.period,
        'month': DateTime.now().toString().substring(0, 7),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    
    await batch.commit(noResult: true);
  }
}

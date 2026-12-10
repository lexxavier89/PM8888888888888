import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/wallet.dart';
import '../models/transaction.dart' as model;
import '../models/budget.dart';

class FirestoreService {
  static final FirestoreService instance = FirestoreService._();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirestoreService._();

  Future<void> syncUser(User user) async {
    await _firestore.collection('users').doc(user.id).set({
      'full_name': user.fullName,
      'email': user.email,
      'phone_number': user.phoneNumber,
      'about': user.about,
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<User?> getUser(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return User(
      id: userId,
      fullName: data['full_name'] as String,
      email: data['email'] as String,
      phoneNumber: data['phone_number'] as String?,
      about: data['about'] as String?,
    );
  }

  Future<void> syncWallet(Wallet wallet, String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('wallets')
        .doc(wallet.id.toString())
        .set({
      'wallet_name': wallet.name,
      'wallet_type': wallet.type,
      'balance': wallet.balance,
      'description': wallet.description,
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<Wallet>> getWallets(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('wallets')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Wallet(
        id: doc.id,
        name: data['wallet_name'] as String,
        type: data['wallet_type'] as String,
        balance: (data['balance'] as num).toDouble(),
        description: data['description'] as String? ?? '',
      );
    }).toList();
  }

  Future<void> deleteWallet(String userId, String walletId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('wallets')
        .doc(walletId)
        .delete();
  }

  Future<void> syncTransaction(model.Transaction transaction, String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .doc(transaction.id.toString())
        .set({
      'wallet_id': transaction.walletId,
      'wallet_name': transaction.walletName,
      'transaction_type': transaction.type,
      'category': transaction.category,
      'amount': transaction.amount,
      'description': transaction.description,
      'destination_wallet_id': transaction.destinationWalletId,
      'transaction_date': transaction.date.toIso8601String(),
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<model.Transaction>> getTransactions(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .orderBy('transaction_date', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return model.Transaction(
        id: doc.id,
        walletId: data['wallet_id'] as String,
        walletName: data['wallet_name'] as String,
        type: data['transaction_type'] as String,
        category: data['category'] as String,
        amount: (data['amount'] as num).toDouble(),
        description: data['description'] as String? ?? '',
        destinationWalletId: data['destination_wallet_id'] as String?,
        date: DateTime.parse(data['transaction_date'] as String),
      );
    }).toList();
  }

  Future<void> syncBudget(Budget budget, String userId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('budgets')
        .doc(budget.id.toString())
        .set({
      'category': budget.category,
      'limit': budget.limit,
      'period': budget.period,
      'spent': budget.spent,
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<Budget>> getBudgets(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('budgets')
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Budget(
        id: doc.id,
        category: data['category'] as String,
        limit: (data['limit'] as num).toDouble(),
        period: data['period'] as String,
        spent: (data['spent'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();
  }

  Future<void> deleteBudget(String userId, String budgetId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('budgets')
        .doc(budgetId)
        .delete();
  }

  Future<void> syncAllUserData(String userId) async {}

  Future<void> deleteMissingDocuments(
    String userId,
    String collectionName,
    List<String> localIds,
  ) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection(collectionName)
        .get();

    final documentsToDelete =
        snapshot.docs.where((doc) => !localIds.contains(doc.id)).toList();

    await Future.wait(documentsToDelete.map((doc) => doc.reference.delete()));
  }

  Future<void> clearAllUserData(String userId) async {
    final walletsSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('wallets')
        .get();
    final transactionsSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .get();
    final budgetsSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('budgets')
        .get();

    await Future.wait([
      ...walletsSnapshot.docs.map((doc) => doc.reference.delete()),
      ...transactionsSnapshot.docs.map((doc) => doc.reference.delete()),
      ...budgetsSnapshot.docs.map((doc) => doc.reference.delete()),
    ]);
  }
}
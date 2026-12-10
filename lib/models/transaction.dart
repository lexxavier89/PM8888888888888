class Transaction {
  final String id;
  final String type; // 'Income' or 'Expense' or 'Transfer'
  final double amount;
  final String category;
  final String walletId;
  final String walletName;
  final String description;
  final DateTime date;
  final String? destinationWalletId;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.walletId,
    required this.walletName,
    required this.description,
    required this.date,
    this.destinationWalletId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'category': category,
      'walletId': walletId,
      'walletName': walletName,
      'description': description,
      'date': date.toIso8601String(),
      'destinationWalletId': destinationWalletId,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      type: json['type'],
      amount: json['amount'],
      category: json['category'],
      walletId: json['walletId'],
      walletName: json['walletName'],
      description: json['description'],
      date: DateTime.parse(json['date']),
      destinationWalletId: json['destinationWalletId'],
    );
  }

  Transaction copyWith({
    String? id,
    String? type,
    double? amount,
    String? category,
    String? walletId,
    String? walletName,
    String? description,
    DateTime? date,
    String? destinationWalletId,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      walletId: walletId ?? this.walletId,
      walletName: walletName ?? this.walletName,
      description: description ?? this.description,
      date: date ?? this.date,
      destinationWalletId: destinationWalletId ?? this.destinationWalletId,
    );
  }
}

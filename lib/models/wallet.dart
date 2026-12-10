class Wallet {
  final String id;
  final String name;
  final String type; // Cash, Bank, Credit Card, E-Wallet
  final String description;
  final double balance;
  final String? icon;

  Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.balance,
    this.icon,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'description': description,
        'balance': balance,
        'icon': icon,
      };

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
        id: json['id'],
        name: json['name'],
        type: json['type'],
        description: json['description'],
        balance: json['balance'],
        icon: json['icon'],
      );

  Wallet copyWith({
    String? id,
    String? name,
    String? type,
    String? description,
    double? balance,
    String? icon,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      balance: balance ?? this.balance,
      icon: icon ?? this.icon,
    );
  }
}

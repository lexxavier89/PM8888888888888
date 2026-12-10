class Budget {
  final String id;
  final String category;
  final double limit;
  final String period; // Weekly, Monthly
  final double spent;
  final String? icon;

  Budget({
    required this.id,
    required this.category,
    required this.limit,
    required this.period,
    this.spent = 0.0,
    this.icon,
  });

  double get remaining => limit - spent;
  int get percentage => spent > 0 ? ((spent / limit) * 100).round() : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'limit': limit,
        'period': period,
        'spent': spent,
        'icon': icon,
      };

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
        id: json['id'],
        category: json['category'],
        limit: json['limit'],
        period: json['period'],
        spent: json['spent'] ?? 0.0,
        icon: json['icon'],
      );

  Budget copyWith({
    String? id,
    String? category,
    double? limit,
    String? period,
    double? spent,
    String? icon,
  }) {
    return Budget(
      id: id ?? this.id,
      category: category ?? this.category,
      limit: limit ?? this.limit,
      period: period ?? this.period,
      spent: spent ?? this.spent,
      icon: icon ?? this.icon,
    );
  }
}

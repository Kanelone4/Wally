enum TransactionType { income, expense }
enum TransactionCategory { needs, wants, savings, income, other }

class Transaction {
  final String? id;
  final String userId;
  final double amount;
  final String description;
  final TransactionCategory category;
  final TransactionType type;
  final DateTime date;
  final DateTime createdAt;

  Transaction({
    this.id,
    required this.userId,
    required this.amount,
    required this.description,
    required this.category,
    required this.type,
    required this.date,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      category: TransactionCategory.values.firstWhere(
            (e) => e.toString().split('.').last == json['category'],
        orElse: () => TransactionCategory.other,
      ),
      type: TransactionType.values.firstWhere(
            (e) => e.toString().split('.').last == json['type'],
      ),
      date: DateTime.parse(json['date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'amount': amount,
      'description': description,
      'category': category.toString().split('.').last,
      'type': type.toString().split('.').last,
      'date': date.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
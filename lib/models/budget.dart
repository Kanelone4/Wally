class Budget {
  final String? id;
  final String userId;
  final int month;
  final int year;
  final double totalBudget;
  final double needsPercentage;
  final double wantsPercentage;
  final double savingsPercentage;
  final DateTime createdAt;

  Budget({
    this.id,
    required this.userId,
    required this.month,
    required this.year,
    required this.totalBudget,
    this.needsPercentage = 0.5,
    this.wantsPercentage = 0.3,
    this.savingsPercentage = 0.2,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      month: json['month'] as int,
      year: json['year'] as int,
      totalBudget: (json['total_budget'] as num).toDouble(),
      needsPercentage: (json['needs_percentage'] as num).toDouble(),
      wantsPercentage: (json['wants_percentage'] as num).toDouble(),
      savingsPercentage: (json['savings_percentage'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'user_id': userId,
      'month': month,
      'year': year,
      'total_budget': totalBudget,
      'needs_percentage': needsPercentage,
      'wants_percentage': wantsPercentage,
      'savings_percentage': savingsPercentage,
      'created_at': createdAt.toIso8601String(),
    };
    if (id != null) {
      json['id'] = id;
    }
    return json;
  }

  Budget copyWith({
    String? id,
    String? userId,
    int? month,
    int? year,
    double? totalBudget,
    double? needsPercentage,
    double? wantsPercentage,
    double? savingsPercentage,
    DateTime? createdAt,
  }) {
    return Budget(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      month: month ?? this.month,
      year: year ?? this.year,
      totalBudget: totalBudget ?? this.totalBudget,
      needsPercentage: needsPercentage ?? this.needsPercentage,
      wantsPercentage: wantsPercentage ?? this.wantsPercentage,
      savingsPercentage: savingsPercentage ?? this.savingsPercentage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

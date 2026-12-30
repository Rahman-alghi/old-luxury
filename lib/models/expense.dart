class Expense {
  final int? id;
  final int amount;
  final DateTime date;
  final String category;
  final String source;
  final String note;
  final String? photo;
  final int createdAt;

  const Expense({
    this.id,
    required this.amount,
    required this.date,
    required this.category,
    required this.source,
    required this.note,
    this.photo,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category,
        'source': source,
        'note': note,
        'photo': photo,
        'created_at': createdAt,
      };

  factory Expense.fromMap(Map<String, Object?> map) => Expense(
        id: (map['id'] as num?)?.toInt(),
        amount: (map['amount'] as num).toInt(),
        date: DateTime.parse(map['date'] as String),
        category: map['category'] as String? ?? '',
        source: map['source'] as String? ?? '',
        note: map['note'] as String? ?? '',
        photo: map['photo'] as String?,
        createdAt: (map['created_at'] as num).toInt(),
      );
}

class SalaryEntry {
  final int? id;
  final String period;
  final String source;
  final int amount;
  final String note;
  final int createdAt;

  const SalaryEntry({
    this.id,
    required this.period,
    required this.source,
    required this.amount,
    required this.note,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'period': period,
        'source': source,
        'amount': amount,
        'note': note,
        'created_at': createdAt,
      };

  factory SalaryEntry.fromMap(Map<String, Object?> map) => SalaryEntry(
        id: (map['id'] as num?)?.toInt(),
        period: map['period'] as String,
        source: map['source'] as String,
        amount: (map['amount'] as num).toInt(),
        note: map['note'] as String? ?? '',
        createdAt: (map['created_at'] as num).toInt(),
      );
}

class Allocation {
  final int? id;
  final int salaryId;
  final String name;
  final int amount;
  final String note;
  final int createdAt;

  const Allocation({
    this.id,
    required this.salaryId,
    required this.name,
    required this.amount,
    required this.note,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'salary_id': salaryId,
        'name': name,
        'amount': amount,
        'note': note,
        'created_at': createdAt,
      };

  factory Allocation.fromMap(Map<String, Object?> map) => Allocation(
        id: (map['id'] as num?)?.toInt(),
        salaryId: (map['salary_id'] as num).toInt(),
        name: map['name'] as String,
        amount: (map['amount'] as num).toInt(),
        note: map['note'] as String? ?? '',
        createdAt: (map['created_at'] as num).toInt(),
      );
}

enum EntryType { deposit, withdraw }

class SavingEntry {
  final int? id;
  final int goalId;
  final int amount;
  final EntryType type;
  final DateTime date;
  final String? note;

  const SavingEntry({
    this.id,
    required this.goalId,
    required this.amount,
    required this.type,
    required this.date,
    this.note,
  });

  factory SavingEntry.fromMap(Map<String, dynamic> m) => SavingEntry(
        id: m['id'] as int?,
        goalId: m['goal_id'] as int,
        amount: m['amount'] as int,
        type: EntryType.values.byName(m['type'] as String),
        date: DateTime.parse(m['date'] as String),
        note: m['note'] as String?,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'goal_id': goalId,
        'amount': amount,
        'type': type.name,
        'date': date.toIso8601String(),
        'note': note,
      };
}
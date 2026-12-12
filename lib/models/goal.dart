class Goal {
  final int? id;
  final String name;
  final int targetAmount; // dalam rupiah
  final DateTime deadline;
  final String? note;
  final DateTime createdAt;
  final int savedAmount; // hasil SUM dari tabel setoran, tidak disimpan di kolom

  const Goal({
    this.id,
    required this.name,
    required this.targetAmount,
    required this.deadline,
    this.note,
    required this.createdAt,
    this.savedAmount = 0,
  });

  double get progress =>
      targetAmount == 0 ? 0 : (savedAmount / targetAmount).clamp(0.0, 1.0);
  int get remaining => (targetAmount - savedAmount).clamp(0, targetAmount);
  bool get isAchieved => savedAmount >= targetAmount;

  int get monthsLeft {
    final now = DateTime.now();
    final m = (deadline.year - now.year) * 12 + (deadline.month - now.month);
    return m < 1 ? 1 : m;
  }
  
  /// Berapa yang harus ditabung per bulan agar target tercapai tepat waktu.
  int get monthlyNeeded => (remaining / monthsLeft).ceil();

  factory Goal.fromMap(Map<String, dynamic> m) => Goal(
        id: m['id'] as int?,
        name: m['name'] as String,
        targetAmount: m['target_amount'] as int,
        deadline: DateTime.parse(m['deadline'] as String),
        note: m['note'] as String?,
        createdAt: DateTime.parse(m['created_at'] as String),
        savedAmount: (m['saved'] as int?) ?? 0,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'target_amount': targetAmount,
        'deadline': deadline.toIso8601String(),
        'note': note,
        'created_at': createdAt.toIso8601String(),
      };
}
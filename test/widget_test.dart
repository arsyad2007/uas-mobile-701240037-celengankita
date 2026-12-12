import 'package:flutter_test/flutter_test.dart';
import 'package:celengan_ku/models/goal.dart';

void main() {
  test('progress dan sisa target dihitung dengan benar', () {
    final goal = Goal(
      name: 'Laptop',
      targetAmount: 1000,
      deadline: DateTime(2027, 1, 1),
      createdAt: DateTime(2026, 12, 12),
      savedAmount: 250,
    );
    expect(goal.progress, 0.25);
    expect(goal.remaining, 750);
    expect(goal.isAchieved, false);
  });
}
import 'package:booklet_exam/models/book.dart';
import 'package:booklet_exam/models/reading_goal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  final books = [
    makeBook('1', 'A', status: ReadingStatus.completed, total: 300, finishedAt: DateTime(2026, 2, 1)),
    makeBook('2', 'B', status: ReadingStatus.completed, total: 200, finishedAt: DateTime(2026, 6, 1)),
    makeBook('3', 'C', status: ReadingStatus.completed, total: 500, finishedAt: DateTime(2025, 12, 31)),
    makeBook('4', 'D', status: ReadingStatus.inProgress, total: 100, current: 50),
  ];

  ReadingGoal goal(GoalType t, int target, int year) =>
      ReadingGoal(title: 'g', type: t, target: target, year: year, createdAt: DateTime(2026, 1, 1));

  test('books goal counts only books finished in the goal year', () {
    expect(goal(GoalType.books, 5, 2026).currentFor(books), 2);
    expect(goal(GoalType.books, 5, 2025).currentFor(books), 1);
  });

  test('pages goal counts finished books and pages already read in books in progress', () {
    // 300 + 200 (завершены в 2026) + 50 (читается сейчас)
    expect(goal(GoalType.pages, 1000, 2026).currentFor(books), 550);
  });

  test('fraction is clamped and achieved flag is set', () {
    final p = goal(GoalType.books, 2, 2026).progressFor(books);
    expect(p.fraction, 1.0);
    expect(p.achieved, isTrue);
    final q = goal(GoalType.books, 4, 2026).progressFor(books);
    expect(q.fraction, 0.5);
    expect(q.achieved, isFalse);
  });
}

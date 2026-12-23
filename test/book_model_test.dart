import 'package:booklet_exam/models/book.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  final now = DateTime(2026, 5, 10);

  group('Book progress', () {
    test('progress and percent are computed from pages', () {
      final b = makeBook('1', 'A', total: 200, current: 50);
      expect(b.progress, 0.25);
      expect(b.percent, 25);
    });

    test('reading the last page completes the book and sets finish date', () {
      final b = makeBook('1', 'A', total: 100).withProgress(100, now: now);
      expect(b.status, ReadingStatus.completed);
      expect(b.finishedAt, now);
    });

    test('page is clamped to total pages', () {
      final b = makeBook('1', 'A', total: 100).withProgress(500, now: now);
      expect(b.currentPage, 100);
    });

    test('partial progress moves book to inProgress', () {
      final b = makeBook('1', 'A', total: 100).withProgress(10, now: now);
      expect(b.status, ReadingStatus.inProgress);
      expect(b.finishedAt, isNull);
    });

    test('zero page resets book to notStarted', () {
      final b = makeBook('1', 'A', total: 100, current: 40, status: ReadingStatus.inProgress).withProgress(0);
      expect(b.status, ReadingStatus.notStarted);
    });

    test('manual completed status fills pages and date', () {
      final b = makeBook('1', 'A', total: 80).withStatus(ReadingStatus.completed, now: now);
      expect(b.currentPage, 80);
      expect(b.finishedAt, now);
    });

    test('manual notStarted status clears progress', () {
      final b = makeBook('1', 'A', total: 80, current: 30, status: ReadingStatus.inProgress)
          .withStatus(ReadingStatus.notStarted);
      expect(b.currentPage, 0);
      expect(b.finishedAt, isNull);
    });
  });
}

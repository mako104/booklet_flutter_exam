import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import 'book.dart';

enum GoalType { books, pages }

/// Цель чтения на год (Firestore: users/{uid}/goals/{id}).
class ReadingGoal extends Equatable {
  const ReadingGoal({
    this.id = '',
    required this.title,
    required this.type,
    required this.target,
    required this.year,
    required this.createdAt,
  });

  final String id;
  final String title;
  final GoalType type;
  final int target;
  final int year;
  final DateTime createdAt;

  /// Прогресс считается по книгам, завершённым в году цели.
  int currentFor(List<Book> books) {
    final done = books.where((b) => b.status == ReadingStatus.completed && b.finishedAt?.year == year);
    switch (type) {
      case GoalType.books:
        return done.length;
      case GoalType.pages:
        return done.fold<int>(0, (sum, b) => sum + b.totalPages);
    }
  }

  GoalProgress progressFor(List<Book> books) => GoalProgress(goal: this, current: currentFor(books));

  Map<String, dynamic> toMap() => {
        'title': title,
        'type': type.name,
        'target': target,
        'year': year,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory ReadingGoal.fromMap(String id, Map<String, dynamic> m) {
    final ts = m['createdAt'];
    return ReadingGoal(
      id: id,
      title: (m['title'] ?? '') as String,
      type: GoalType.values.firstWhere((t) => t.name == m['type'], orElse: () => GoalType.books),
      target: (m['target'] as num?)?.toInt() ?? 1,
      year: (m['year'] as num?)?.toInt() ?? DateTime.now().year,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, title, type, target, year, createdAt];
}

class GoalProgress extends Equatable {
  const GoalProgress({required this.goal, required this.current});

  final ReadingGoal goal;
  final int current;

  double get fraction => goal.target <= 0 ? 0 : (current / goal.target).clamp(0.0, 1.0);
  bool get achieved => goal.target > 0 && current >= goal.target;

  @override
  List<Object?> get props => [goal, current];
}

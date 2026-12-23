import 'dart:async';

import 'package:booklet_exam/models/book.dart';
import 'package:booklet_exam/models/catalog_book.dart';
import 'package:booklet_exam/models/reading_goal.dart';
import 'package:booklet_exam/repositories/books_repository.dart';
import 'package:booklet_exam/repositories/catalog_repository.dart';
import 'package:booklet_exam/repositories/goals_repository.dart';

Book makeBook(String id, String title,
        {BookTag tag = BookTag.hobby,
        ReadingStatus status = ReadingStatus.notStarted,
        int total = 0,
        int current = 0,
        bool fav = false,
        DateTime? finishedAt,
        String author = 'Author'}) =>
    Book(
      id: id,
      title: title,
      author: author,
      tag: tag,
      status: status,
      totalPages: total,
      currentPage: current,
      isFavorite: fav,
      addedAt: DateTime(2026, 1, 1),
      finishedAt: finishedAt,
    );

class FakeBooksRepository implements BooksRepository {
  final StreamController<List<Book>> controller = StreamController<List<Book>>.broadcast();
  final List<Book> added = [];
  final List<Book> updated = [];
  final List<String> deleted = [];
  Object? failWith;

  @override
  Stream<List<Book>> watchBooks(String uid) => controller.stream;

  @override
  Future<void> addBook(String uid, Book book) async {
    if (failWith != null) throw failWith!;
    added.add(book);
  }

  @override
  Future<void> updateBook(String uid, Book book) async {
    if (failWith != null) throw failWith!;
    updated.add(book);
  }

  @override
  Future<void> deleteBook(String uid, String bookId) async {
    if (failWith != null) throw failWith!;
    deleted.add(bookId);
  }
}

class FakeGoalsRepository implements GoalsRepository {
  final StreamController<List<ReadingGoal>> controller = StreamController<List<ReadingGoal>>.broadcast();
  final List<ReadingGoal> added = [];

  @override
  Stream<List<ReadingGoal>> watchGoals(String uid) => controller.stream;

  @override
  Future<void> addGoal(String uid, ReadingGoal goal) async => added.add(goal);

  @override
  Future<void> deleteGoal(String uid, String goalId) async {}
}

class FakeCatalogRepository implements CatalogRepository {
  List<CatalogBook> result = const [];
  Object? failWith;
  int calls = 0;

  @override
  Future<List<CatalogBook>> search(String query) async {
    calls++;
    if (failWith != null) throw failWith!;
    return result;
  }
}

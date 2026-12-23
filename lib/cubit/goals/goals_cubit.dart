import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_mapper.dart';
import '../../models/book.dart';
import '../../models/reading_goal.dart';
import '../../repositories/books_repository.dart';
import '../../repositories/goals_repository.dart';
import '../library/library_state.dart' show LoadStatus;

class GoalsState extends Equatable {
  const GoalsState({
    this.status = LoadStatus.loading,
    this.goals = const [],
    this.booksThisYear = 0,
    this.pagesThisYear = 0,
    this.errorKey,
    this.actionErrorKey,
    this.actionErrorId = 0,
  });

  final LoadStatus status;
  final List<GoalProgress> goals;
  final int booksThisYear;
  final int pagesThisYear;
  final String? errorKey;
  final String? actionErrorKey;
  final int actionErrorId;

  GoalsState copyWith({
    LoadStatus? status,
    List<GoalProgress>? goals,
    int? booksThisYear,
    int? pagesThisYear,
    String? errorKey,
    String? actionErrorKey,
    int? actionErrorId,
  }) =>
      GoalsState(
        status: status ?? this.status,
        goals: goals ?? this.goals,
        booksThisYear: booksThisYear ?? this.booksThisYear,
        pagesThisYear: pagesThisYear ?? this.pagesThisYear,
        errorKey: errorKey,
        actionErrorKey: actionErrorKey,
        actionErrorId: actionErrorId ?? this.actionErrorId,
      );

  @override
  List<Object?> get props =>
      [status, goals, booksThisYear, pagesThisYear, errorKey, actionErrorKey, actionErrorId];
}

/// Цели чтения и их прогресс (считается по завершённым книгам).
class GoalsCubit extends Cubit<GoalsState> {
  GoalsCubit(this._goalsRepo, this._booksRepo, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        super(const GoalsState());

  final GoalsRepository _goalsRepo;
  final BooksRepository _booksRepo;
  final DateTime Function() _clock;

  StreamSubscription<List<ReadingGoal>>? _goalsSub;
  StreamSubscription<List<Book>>? _booksSub;
  List<ReadingGoal>? _goals;
  List<Book>? _books;
  String? _uid;

  void bind(String uid) {
    _goalsSub?.cancel();
    _booksSub?.cancel();
    _uid = uid;
    _goals = null;
    _books = null;
    emit(const GoalsState());
    _goalsSub = _goalsRepo.watchGoals(uid).listen((g) {
      _goals = g;
      _recompute();
    }, onError: _onError);
    _booksSub = _booksRepo.watchBooks(uid).listen((b) {
      _books = b;
      _recompute();
    }, onError: _onError);
  }

  void unbind() {
    _goalsSub?.cancel();
    _booksSub?.cancel();
    _uid = null;
    _goals = null;
    _books = null;
    emit(const GoalsState());
  }

  void retry() {
    final uid = _uid;
    if (uid != null) bind(uid);
  }

  void _onError(Object e) => emit(state.copyWith(status: LoadStatus.failure, errorKey: mapError(e)));

  void _recompute() {
    final goals = _goals;
    final books = _books;
    if (goals == null || books == null) return;
    final year = _clock().year;
    final done = books.where((b) => b.status == ReadingStatus.completed && b.finishedAt?.year == year);
    final sorted = [...goals]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(state.copyWith(
      status: LoadStatus.success,
      goals: sorted.map((g) => g.progressFor(books)).toList(),
      booksThisYear: done.length,
      pagesThisYear: done.fold<int>(0, (s, b) => s + b.totalPages),
    ));
  }

  Future<void> addGoal({required String title, required GoalType type, required int target, required int year}) =>
      _run((uid) => _goalsRepo.addGoal(
            uid,
            ReadingGoal(title: title.trim(), type: type, target: target, year: year, createdAt: _clock()),
          ));

  Future<void> deleteGoal(String id) => _run((uid) => _goalsRepo.deleteGoal(uid, id));

  Future<void> _run(Future<void> Function(String uid) op) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await op(uid);
    } catch (e) {
      emit(state.copyWith(actionErrorKey: mapError(e), actionErrorId: state.actionErrorId + 1));
    }
  }

  @override
  Future<void> close() {
    _goalsSub?.cancel();
    _booksSub?.cancel();
    return super.close();
  }
}

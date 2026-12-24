import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_mapper.dart';
import '../../models/book.dart';
import '../../repositories/books_repository.dart';
import '../../services/preferences_service.dart';
import 'library_state.dart';

/// Бизнес-логика библиотеки: подписка на Firestore, поиск/фильтры/сортировка и CRUD.
class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit(this._repo, this._prefs)
      : super(LibraryState(sort: _sortFromName(_prefs.librarySort)));

  final BooksRepository _repo;
  final PreferencesService _prefs;
  StreamSubscription<List<Book>>? _sub;
  String? _uid;
  Timer? _loadTimeout;

  static LibrarySort _sortFromName(String name) =>
      LibrarySort.values.firstWhere((s) => s.name == name, orElse: () => LibrarySort.recent);

  // ----- подписка на данные -----
  void bind(String uid) {
    _sub?.cancel();
    _uid = uid;
    emit(state.copyWith(status: LoadStatus.loading, books: const []));
    _loadTimeout?.cancel();
    _loadTimeout = Timer(const Duration(seconds: 8), () {
      if (!isClosed && state.status == LoadStatus.loading) {
        emit(state.copyWith(status: LoadStatus.failure, errorKey: 'err_network'));
      }
    });
    _sub = _repo.watchBooks(uid).listen(
      (books) {
        _loadTimeout?.cancel();
        emit(state.copyWith(status: LoadStatus.success, books: books));
      },
      onError: (Object e) => emit(state.copyWith(status: LoadStatus.failure, errorKey: mapError(e))),
    );
  }

  void unbind() {
    _loadTimeout?.cancel();
    _sub?.cancel();
    _sub = null;
    _uid = null;
    emit(LibraryState(sort: state.sort));
  }

  void retry() {
    final uid = _uid;
    if (uid != null) bind(uid);
  }

  // ----- поиск и фильтры -----
  void setQuery(String q) => emit(state.copyWith(query: q));

  void setTag(BookTag? tag) => emit(tag == null ? state.copyWith(clearTag: true) : state.copyWith(tag: tag));

  void setReadingStatus(ReadingStatus? s) =>
      emit(s == null ? state.copyWith(clearReadingStatus: true) : state.copyWith(readingStatus: s));

  void toggleFavoritesOnly() => emit(state.copyWith(favoritesOnly: !state.favoritesOnly));

  void clearFilters() =>
      emit(state.copyWith(query: '', clearTag: true, clearReadingStatus: true, favoritesOnly: false));

  Future<void> setSort(LibrarySort sort) async {
    emit(state.copyWith(sort: sort));
    await _prefs.setLibrarySort(sort.name);
  }

  // ----- CRUD -----
  Book? byId(String id) {
    for (final b in state.books) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<void> addBook(Book book) => _run((uid) => _repo.addBook(uid, book));

  Future<void> updateBook(Book book) => _run((uid) => _repo.updateBook(uid, book));

  Future<void> deleteBook(String id) => _run((uid) => _repo.deleteBook(uid, id));

  Future<void> toggleFavorite(Book book) => updateBook(book.copyWith(isFavorite: !book.isFavorite));

  Future<void> setProgress(Book book, int page) => updateBook(book.withProgress(page));

  Future<void> setStatus(Book book, ReadingStatus status) => updateBook(book.withStatus(status));

  Future<void> saveNotes(Book book, String notes) => updateBook(book.copyWith(notes: notes.trim()));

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
    _loadTimeout?.cancel();
    _sub?.cancel();
    return super.close();
  }
}

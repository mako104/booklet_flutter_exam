import 'package:equatable/equatable.dart';

import '../../models/book.dart';

enum LoadStatus { loading, success, failure }

enum LibrarySort { recent, titleAsc, titleDesc, progress }

class LibraryState extends Equatable {
  const LibraryState({
    this.status = LoadStatus.loading,
    this.books = const [],
    this.query = '',
    this.tag,
    this.readingStatus,
    this.favoritesOnly = false,
    this.sort = LibrarySort.recent,
    this.errorKey,
    this.actionErrorKey,
    this.actionErrorId = 0,
  });

  final LoadStatus status;
  final List<Book> books;
  final String query;
  final BookTag? tag;
  final ReadingStatus? readingStatus;
  final bool favoritesOnly;
  final LibrarySort sort;

  /// Ошибка загрузки (экран с кнопкой «Повторить»).
  final String? errorKey;

  /// Ошибка операции CRUD (SnackBar); [actionErrorId] делает каждое событие уникальным.
  final String? actionErrorKey;
  final int actionErrorId;

  bool get hasFilters => query.trim().isNotEmpty || tag != null || readingStatus != null || favoritesOnly;

  /// Книги после применения поиска, фильтров и сортировки.
  List<Book> get filtered {
    final q = query.trim().toLowerCase();
    final list = books.where((b) {
      if (q.isNotEmpty &&
          !(b.title.toLowerCase().contains(q) ||
              b.author.toLowerCase().contains(q) ||
              b.description.toLowerCase().contains(q))) {
        return false;
      }
      if (tag != null && b.tag != tag) return false;
      if (readingStatus != null && b.status != readingStatus) return false;
      if (favoritesOnly && !b.isFavorite) return false;
      return true;
    }).toList();
    switch (sort) {
      case LibrarySort.recent:
        list.sort((a, b) => b.addedAt.compareTo(a.addedAt));
      case LibrarySort.titleAsc:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case LibrarySort.titleDesc:
        list.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
      case LibrarySort.progress:
        list.sort((a, b) => b.progress.compareTo(a.progress));
    }
    return list;
  }

  LibraryState copyWith({
    LoadStatus? status,
    List<Book>? books,
    String? query,
    BookTag? tag,
    bool clearTag = false,
    ReadingStatus? readingStatus,
    bool clearReadingStatus = false,
    bool? favoritesOnly,
    LibrarySort? sort,
    String? errorKey,
    String? actionErrorKey,
    int? actionErrorId,
  }) =>
      LibraryState(
        status: status ?? this.status,
        books: books ?? this.books,
        query: query ?? this.query,
        tag: clearTag ? null : (tag ?? this.tag),
        readingStatus: clearReadingStatus ? null : (readingStatus ?? this.readingStatus),
        favoritesOnly: favoritesOnly ?? this.favoritesOnly,
        sort: sort ?? this.sort,
        errorKey: errorKey,
        actionErrorKey: actionErrorKey,
        actionErrorId: actionErrorId ?? this.actionErrorId,
      );

  @override
  List<Object?> get props =>
      [status, books, query, tag, readingStatus, favoritesOnly, sort, errorKey, actionErrorKey, actionErrorId];
}

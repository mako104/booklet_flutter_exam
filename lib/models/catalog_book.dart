import 'package:equatable/equatable.dart';

import 'book.dart';

/// Книга из онлайн-каталога (результат запроса к Open Library).
class CatalogBook extends Equatable {
  const CatalogBook({
    required this.key,
    required this.title,
    this.author = '',
    this.year,
    this.pages = 0,
    this.coverUrl,
  });

  final String key;
  final String title;
  final String author;
  final int? year;
  final int pages;
  final String? coverUrl;

  /// Преобразование в запись личной библиотеки.
  Book toBook({DateTime? now}) => Book(
        title: title,
        author: author,
        totalPages: pages,
        coverUrl: coverUrl,
        addedAt: now ?? DateTime.now(),
      );

  @override
  List<Object?> get props => [key, title, author, year, pages, coverUrl];
}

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
    this.onlineId,
  });

  final String key;
  final String title;
  final String author;
  final int? year;
  final int pages;
  final String? coverUrl;

  /// Идентификатор на Internet Archive, если книгу можно читать бесплатно онлайн.
  final String? onlineId;

  bool get isFreeToRead => onlineId != null;

  /// Преобразование в запись личной библиотеки.
  Book toBook({DateTime? now}) => Book(
        title: title,
        author: author,
        totalPages: pages,
        coverUrl: coverUrl,
        onlineId: onlineId,
        addedAt: now ?? DateTime.now(),
      );

  @override
  List<Object?> get props => [key, title, author, year, pages, coverUrl, onlineId];
}

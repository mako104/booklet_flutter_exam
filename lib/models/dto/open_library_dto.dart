import '../catalog_book.dart';

/// DTO ответа Open Library Search API (https://openlibrary.org/dev/docs/api/search).
class OpenLibrarySearchResponse {
  const OpenLibrarySearchResponse({required this.numFound, required this.docs});

  final int numFound;
  final List<OpenLibraryDoc> docs;

  factory OpenLibrarySearchResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['docs'];
    return OpenLibrarySearchResponse(
      numFound: (json['numFound'] as num?)?.toInt() ?? 0,
      docs: raw is List
          ? raw.whereType<Map<String, dynamic>>().map(OpenLibraryDoc.fromJson).toList()
          : const [],
    );
  }
}

class OpenLibraryDoc {
  const OpenLibraryDoc({
    required this.key,
    required this.title,
    this.authorNames = const [],
    this.firstPublishYear,
    this.pages,
    this.coverId,
  });

  final String key;
  final String title;
  final List<String> authorNames;
  final int? firstPublishYear;
  final int? pages;
  final int? coverId;

  factory OpenLibraryDoc.fromJson(Map<String, dynamic> json) {
    final authors = json['author_name'];
    return OpenLibraryDoc(
      key: (json['key'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      authorNames: authors is List ? authors.whereType<String>().toList() : const [],
      firstPublishYear: (json['first_publish_year'] as num?)?.toInt(),
      pages: (json['number_of_pages_median'] as num?)?.toInt(),
      coverId: (json['cover_i'] as num?)?.toInt(),
    );
  }

  CatalogBook toDomain() => CatalogBook(
        key: key,
        title: title,
        author: authorNames.join(', '),
        year: firstPublishYear,
        pages: pages ?? 0,
        coverUrl: coverId == null ? null : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg',
      );
}

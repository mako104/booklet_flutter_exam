import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum BookTag { work, university, hobby }

enum ReadingStatus { notStarted, inProgress, completed }

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

/// Основная сущность приложения — книга пользователя
/// (Firestore: users/{uid}/books/{id}).
class Book extends Equatable {
  const Book({
    this.id = '',
    required this.title,
    this.author = '',
    this.description = '',
    this.tag = BookTag.hobby,
    this.status = ReadingStatus.notStarted,
    this.totalPages = 0,
    this.currentPage = 0,
    this.isFavorite = false,
    this.notes = '',
    this.coverUrl,
    this.pdfPath,
    this.onlineId,
    required this.addedAt,
    this.finishedAt,
  });

  final String id;
  final String title;
  final String author;
  final String description;
  final BookTag tag;
  final ReadingStatus status;
  final int totalPages;
  final int currentPage;
  final bool isFavorite;
  final String notes;
  final String? coverUrl;

  /// Локальный путь к прикреплённому PDF-файлу (читалка); null — файла нет.
  final String? pdfPath;

  /// Идентификатор книги на Internet Archive для бесплатного чтения онлайн; null — нет.
  final String? onlineId;
  final DateTime addedAt;
  final DateTime? finishedAt;

  /// Доля прочитанного 0..1.
  double get progress {
    if (totalPages <= 0) return status == ReadingStatus.completed ? 1 : 0;
    return (currentPage / totalPages).clamp(0.0, 1.0);
  }

  int get percent => (progress * 100).round();

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? description,
    BookTag? tag,
    ReadingStatus? status,
    int? totalPages,
    int? currentPage,
    bool? isFavorite,
    String? notes,
    String? coverUrl,
    String? pdfPath,
    bool clearPdf = false,
    String? onlineId,
    DateTime? addedAt,
    DateTime? finishedAt,
    bool clearFinishedAt = false,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      description: description ?? this.description,
      tag: tag ?? this.tag,
      status: status ?? this.status,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      isFavorite: isFavorite ?? this.isFavorite,
      notes: notes ?? this.notes,
      coverUrl: coverUrl ?? this.coverUrl,
      pdfPath: clearPdf ? null : (pdfPath ?? this.pdfPath),
      onlineId: onlineId ?? this.onlineId,
      addedAt: addedAt ?? this.addedAt,
      finishedAt: clearFinishedAt ? null : (finishedAt ?? this.finishedAt),
    );
  }

  /// Обновляет текущую страницу и автоматически выставляет статус чтения.
  Book withProgress(int page, {DateTime? now}) {
    final time = now ?? DateTime.now();
    var p = page < 0 ? 0 : page;
    if (totalPages > 0 && p > totalPages) p = totalPages;
    if (p == 0) {
      return copyWith(currentPage: 0, status: ReadingStatus.notStarted, clearFinishedAt: true);
    }
    if (totalPages > 0 && p >= totalPages) {
      return copyWith(currentPage: p, status: ReadingStatus.completed, finishedAt: finishedAt ?? time);
    }
    return copyWith(currentPage: p, status: ReadingStatus.inProgress, clearFinishedAt: true);
  }

  /// Ручная смена статуса согласует страницы и дату завершения.
  Book withStatus(ReadingStatus newStatus, {DateTime? now}) {
    final time = now ?? DateTime.now();
    switch (newStatus) {
      case ReadingStatus.notStarted:
        return copyWith(status: newStatus, currentPage: 0, clearFinishedAt: true);
      case ReadingStatus.inProgress:
        return copyWith(status: newStatus, clearFinishedAt: true);
      case ReadingStatus.completed:
        return copyWith(
          status: newStatus,
          currentPage: totalPages > 0 ? totalPages : currentPage,
          finishedAt: finishedAt ?? time,
        );
    }
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'author': author,
        'description': description,
        'tag': tag.name,
        'status': status.name,
        'totalPages': totalPages,
        'currentPage': currentPage,
        'isFavorite': isFavorite,
        'notes': notes,
        'coverUrl': coverUrl,
        'pdfPath': pdfPath,
        'onlineId': onlineId,
        'addedAt': Timestamp.fromDate(addedAt),
        'finishedAt': finishedAt == null ? null : Timestamp.fromDate(finishedAt!),
      };

  factory Book.fromMap(String id, Map<String, dynamic> m) {
    DateTime? date(Object? v) => v is Timestamp ? v.toDate() : null;
    return Book(
      id: id,
      title: (m['title'] ?? '') as String,
      author: (m['author'] ?? '') as String,
      description: (m['description'] ?? '') as String,
      tag: _enumByName(BookTag.values, m['tag'], BookTag.hobby),
      status: _enumByName(ReadingStatus.values, m['status'], ReadingStatus.notStarted),
      totalPages: (m['totalPages'] as num?)?.toInt() ?? 0,
      currentPage: (m['currentPage'] as num?)?.toInt() ?? 0,
      isFavorite: (m['isFavorite'] as bool?) ?? false,
      notes: (m['notes'] ?? '') as String,
      coverUrl: m['coverUrl'] as String?,
      pdfPath: m['pdfPath'] as String?,
      onlineId: m['onlineId'] as String?,
      addedAt: date(m['addedAt']) ?? DateTime.now(),
      finishedAt: date(m['finishedAt']),
    );
  }

  @override
  List<Object?> get props => [
        id, title, author, description, tag, status, totalPages, currentPage,
        isFavorite, notes, coverUrl, pdfPath, onlineId, addedAt, finishedAt,
      ];
}

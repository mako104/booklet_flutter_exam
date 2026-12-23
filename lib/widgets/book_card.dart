import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/book.dart';
import 'animations.dart';
import 'cover_image.dart';

IconData statusIcon(ReadingStatus s) => switch (s) {
      ReadingStatus.notStarted => Icons.play_circle_outline,
      ReadingStatus.inProgress => Icons.hourglass_top,
      ReadingStatus.completed => Icons.check_circle,
    };

/// Карточка книги для списков: обложка (Hero), название, автор, тег, прогресс, избранное.
class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    required this.index,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Book book;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final done = book.status == ReadingStatus.completed;
    return FadeSlideIn(
      index: index,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'cover_${book.id}',
                  child: CoverImage(url: book.coverUrl, width: 72, height: 104),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(book.title,
                                style: tt.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ),
                          AnimatedFavoriteButton(isFavorite: book.isFavorite, onPressed: onToggleFavorite),
                        ],
                      ),
                      if (book.author.isNotEmpty)
                        Text(book.author,
                            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.label, size: 14, color: cs.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(context.tr('tag_${book.tag.name}'), style: tt.labelSmall),
                          ]),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(statusIcon(book.status), size: 14, color: done ? Colors.green : cs.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(context.tr('status_${book.status.name}'), style: tt.labelSmall),
                          ]),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AnimatedProgressBar(value: book.progress, color: done ? Colors.green : null),
                      const SizedBox(height: 4),
                      Text(
                        book.totalPages > 0
                            ? context.tr('pages_progress', args: {
                                'current': '${book.currentPage}',
                                'total': '${book.totalPages}',
                                'percent': '${book.percent}',
                              })
                            : context.tr('pages_unknown'),
                        style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

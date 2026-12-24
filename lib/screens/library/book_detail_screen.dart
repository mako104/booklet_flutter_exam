import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../cubit/library/library_cubit.dart';
import '../../cubit/library/library_state.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book.dart';
import '../../widgets/animations.dart';
import '../../widgets/book_card.dart' show statusIcon;
import '../../widgets/cover_image.dart';
import '../reader/online_reader_screen.dart';
import '../reader/pdf_reader_screen.dart';
import 'book_form_screen.dart';

/// Детали книги: прогресс чтения, статус, заметки, избранное, редактирование и удаление.
class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LibraryCubit, LibraryState>(
      builder: (context, state) {
        final cubit = context.read<LibraryCubit>();
        final book = cubit.byId(bookId);
        if (book == null) {
          // книга удалена (или ещё не загружена)
          return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              AnimatedFavoriteButton(isFavorite: book.isFavorite, onPressed: () => cubit.toggleFavorite(book)),
              IconButton(
                tooltip: context.tr('edit'),
                icon: const Icon(Icons.edit),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => BookFormScreen(book: book))),
              ),
              IconButton(
                tooltip: context.tr('delete'),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, cubit, book),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CoverImage(url: book.coverUrl, width: 150, height: 220, radius: 12),
              ),
              const SizedBox(height: 16),
              Text(book.title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              if (book.author.isNotEmpty)
                Text(book.author,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Chip(
                    avatar: const Icon(Icons.label, size: 16),
                    label: Text(context.tr('tag_${book.tag.name}')),
                  ),
                  const SizedBox(width: 8),
                  Text(context.tr('added_on', args: {'date': DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(book.addedAt)}),
                      style: Theme.of(context).textTheme.labelMedium),
                ],
              ),
              if (book.pdfPath != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => PdfReaderScreen(bookId: book.id))),
                  icon: const Icon(Icons.chrome_reader_mode),
                  label: Text(context.tr('read_book')),
                ),
              ],
              if (book.onlineId != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => OnlineReaderScreen(onlineId: book.onlineId!, title: book.title))),
                  icon: const Icon(Icons.public),
                  label: Text(context.tr('read_online')),
                ),
              ],
              const SizedBox(height: 16),
              _ProgressCard(book: book),
              const SizedBox(height: 12),
              _StatusCard(book: book),
              if (book.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('book_description'), style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 6),
                        Text(book.description),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _NotesCard(book: book),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, LibraryCubit cubit, Book book) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('delete_book_title')),
        content: Text(c.tr('delete_book_text', args: {'title': book.title})),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(c.tr('cancel'))),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(c.tr('delete'), style: TextStyle(color: Theme.of(c).colorScheme.error)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      cubit.deleteBook(book.id);
      Navigator.of(context).pop();
    }
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(context.tr('progress'), style: tt.titleSmall)),
                Text('${book.percent}%', style: tt.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedProgressBar(value: book.progress, height: 10, color: book.progress >= 1 ? Colors.green : null),
            const SizedBox(height: 8),
            Text(book.totalPages > 0
                ? context.tr('pages_of', args: {'current': '${book.currentPage}', 'total': '${book.totalPages}'})
                : context.tr('pages_unknown')),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: book.totalPages > 0 ? () => _editProgress(context) : null,
                icon: const Icon(Icons.bookmark_added),
                label: Text(context.tr('update_progress')),
              ),
            ),
            if (book.totalPages == 0)
              Text(context.tr('set_pages_hint'), style: tt.bodySmall),
          ],
        ),
      ),
    );
  }

  Future<void> _editProgress(BuildContext context) async {
    final cubit = context.read<LibraryCubit>();
    var value = book.currentPage.toDouble();
    final result = await showDialog<int>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(c.tr('update_progress')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(c.tr('pages_of', args: {'current': '${value.round()}', 'total': '${book.totalPages}'})),
              Slider(
                value: value,
                min: 0,
                max: book.totalPages.toDouble(),
                divisions: book.totalPages,
                label: '${value.round()}',
                onChanged: (v) => setState(() => value = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(c.tr('cancel'))),
            TextButton(onPressed: () => Navigator.of(c).pop(value.round()), child: Text(c.tr('save'))),
          ],
        ),
      ),
    );
    if (result != null) cubit.setProgress(book, result);
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LibraryCubit>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('reading_status'), style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ReadingStatus>(
                showSelectedIcon: false,
                segments: [
                  for (final s in ReadingStatus.values)
                    ButtonSegment<ReadingStatus>(
                      value: s,
                      icon: Icon(statusIcon(s), size: 18),
                      label: Text(context.tr('status_${s.name}'), overflow: TextOverflow.ellipsis),
                    ),
                ],
                selected: {book.status},
                onSelectionChanged: (set) => cubit.setStatus(book, set.first),
              ),
            ),
            if (book.finishedAt != null) ...[
              const SizedBox(height: 8),
              Text(context.tr('finished_on', args: {
                'date': DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(book.finishedAt!),
              })),
            ],
          ],
        ),
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(context.tr('notes'), style: tt.titleSmall)),
                IconButton(
                  tooltip: context.tr('edit'),
                  icon: const Icon(Icons.edit_note),
                  onPressed: () => _editNotes(context),
                ),
              ],
            ),
            Text(book.notes.isEmpty ? context.tr('notes_empty') : book.notes),
          ],
        ),
      ),
    );
  }

  Future<void> _editNotes(BuildContext context) async {
    final cubit = context.read<LibraryCubit>();
    final controller = TextEditingController(text: book.notes);
    final result = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('notes')),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 4,
          maxLines: 8,
          decoration: InputDecoration(hintText: c.tr('notes_hint')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(c.tr('cancel'))),
          TextButton(onPressed: () => Navigator.of(c).pop(controller.text), child: Text(c.tr('save'))),
        ],
      ),
    );
    controller.dispose();
    if (result != null) cubit.saveNotes(book, result);
  }
}

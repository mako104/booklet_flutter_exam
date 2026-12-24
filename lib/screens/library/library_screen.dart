import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/library/library_cubit.dart';
import '../../cubit/library/library_state.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book.dart';
import '../../widgets/book_card.dart';
import '../../widgets/state_views.dart';
import 'book_detail_screen.dart';
import 'book_form_screen.dart';

/// Вкладка 1 — личная библиотека: поиск, фильтры, сортировка, CRUD.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LibraryCubit, LibraryState>(
      listenWhen: (a, b) => a.actionErrorId != b.actionErrorId && b.actionErrorKey != null,
      listener: (context, state) => showSnack(context, state.actionErrorKey!, error: true),
      builder: (context, state) {
        final cubit = context.read<LibraryCubit>();
        if (state.query.isEmpty && _search.text.isNotEmpty) _search.clear();
        return Scaffold(
          appBar: AppBar(
            title: Text(context.tr('library_title')),
            actions: [
              IconButton(
                tooltip: context.tr('favorites_only'),
                onPressed: cubit.toggleFavoritesOnly,
                icon: Icon(state.favoritesOnly ? Icons.favorite : Icons.favorite_border),
              ),
              PopupMenuButton<LibrarySort>(
                tooltip: context.tr('sort'),
                icon: const Icon(Icons.sort),
                initialValue: state.sort,
                onSelected: cubit.setSort,
                itemBuilder: (_) => [
                  for (final s in LibrarySort.values)
                    CheckedPopupMenuItem<LibrarySort>(
                      value: s,
                      checked: s == state.sort,
                      child: Text(context.tr('sort_${s.name}')),
                    ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: null,
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const BookFormScreen())),
            icon: const Icon(Icons.add),
            label: Text(context.tr('add_book')),
          ),
          body: switch (state.status) {
            LoadStatus.loading => const LoadingView(),
            LoadStatus.failure => ErrorView(messageKey: state.errorKey, onRetry: cubit.retry),
            LoadStatus.success => _content(context, state, cubit),
          },
        );
      },
    );
  }

  Widget _content(BuildContext context, LibraryState state, LibraryCubit cubit) {
    final books = state.filtered;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _search,
            onChanged: cubit.setQuery,
            decoration: InputDecoration(
              hintText: context.tr('search_hint'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: state.query.isEmpty
                  ? null
                  : IconButton(icon: const Icon(Icons.close), onPressed: () => cubit.setQuery('')),
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final s in ReadingStatus.values)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    showCheckmark: false,
                    avatar: Icon(statusIcon(s), size: 16),
                    label: Text(context.tr('status_${s.name}')),
                    selected: state.readingStatus == s,
                    onSelected: (sel) => cubit.setReadingStatus(sel ? s : null),
                  ),
                ),
              for (final t in BookTag.values)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    showCheckmark: false,
                    label: Text(context.tr('tag_${t.name}')),
                    selected: state.tag == t,
                    onSelected: (sel) => cubit.setTag(sel ? t : null),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(context.tr('books_found', args: {'n': '${books.length}'}),
                    style: Theme.of(context).textTheme.labelLarge),
              ),
              if (state.hasFilters)
                TextButton.icon(
                  onPressed: cubit.clearFilters,
                  icon: const Icon(Icons.clear, size: 16),
                  label: Text(context.tr('reset_filters')),
                ),
            ],
          ),
        ),
        Expanded(
          child: books.isEmpty
              ? (state.books.isEmpty
                  ? EmptyView(
                      icon: Icons.menu_book,
                      titleKey: 'library_empty',
                      subtitleKey: 'library_empty_hint',
                      action: FilledButton.icon(
                        onPressed: () => Navigator.of(context)
                            .push(MaterialPageRoute<void>(builder: (_) => const BookFormScreen())),
                        icon: const Icon(Icons.add),
                        label: Text(context.tr('add_book')),
                      ),
                    )
                  : const EmptyView(icon: Icons.search_off, titleKey: 'nothing_found', subtitleKey: 'nothing_found_hint'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                  itemCount: books.length,
                  itemBuilder: (context, i) {
                    final book = books[i];
                    return BookCard(
                      key: ValueKey(book.id),
                      book: book,
                      index: i,
                      onToggleFavorite: () => cubit.toggleFavorite(book),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => BookDetailScreen(bookId: book.id)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

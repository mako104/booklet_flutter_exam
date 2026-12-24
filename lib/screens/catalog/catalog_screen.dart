import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/catalog/catalog_cubit.dart';
import '../../cubit/library/library_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/catalog_book.dart';
import '../../widgets/animations.dart';
import '../../widgets/cover_image.dart';
import '../../widgets/state_views.dart';
import '../reader/online_reader_screen.dart';

/// Вкладка 2 — онлайн-каталог (Open Library API через Retrofit + Dio).
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _controller = TextEditingController();
  bool _onlyFree = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    context.read<CatalogCubit>().search(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('catalog_title'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: context.tr('catalog_search_hint'),
                prefixIcon: const Icon(Icons.public),
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                showCheckmark: false,
                avatar: const Icon(Icons.lock_open, size: 16),
                label: Text(context.tr('only_free')),
                selected: _onlyFree,
                onSelected: (v) => setState(() => _onlyFree = v),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<CatalogCubit, CatalogState>(
              builder: (context, state) => switch (state.status) {
                CatalogStatus.initial =>
                  const EmptyView(icon: Icons.travel_explore, titleKey: 'catalog_initial', subtitleKey: 'catalog_initial_hint'),
                CatalogStatus.loading => const LoadingView(),
                CatalogStatus.empty =>
                  const EmptyView(icon: Icons.search_off, titleKey: 'catalog_empty', subtitleKey: 'catalog_empty_hint'),
                CatalogStatus.failure =>
                  ErrorView(messageKey: state.errorKey, onRetry: context.read<CatalogCubit>().retry),
                CatalogStatus.success => _ResultsList(
                    results: _onlyFree ? state.results.where((b) => b.isFreeToRead).toList() : state.results),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.results});

  final List<CatalogBook> results;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryCubit>().state.books;
    bool inLibrary(CatalogBook c) => library.any(
        (b) => b.title.toLowerCase() == c.title.toLowerCase() && b.author.toLowerCase() == c.author.toLowerCase());
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    if (results.isEmpty) {
      return const EmptyView(icon: Icons.lock_open, titleKey: 'catalog_empty', subtitleKey: 'free_empty_hint');
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: results.length,
      itemBuilder: (context, i) {
        final item = results[i];
        final added = inLibrary(item);
        final meta = [
          if (item.year != null) '${item.year}',
          if (item.pages > 0) context.tr('pages_short', args: {'n': '${item.pages}'}),
        ].join(' • ');
        return FadeSlideIn(
          index: i,
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CoverImage(url: item.coverUrl, width: 56, height: 82),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title, style: tt.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                        if (item.author.isNotEmpty)
                          Text(item.author,
                              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        if (meta.isNotEmpty) Text(meta, style: tt.labelSmall),
                        if (item.isFreeToRead)
                          TextButton.icon(
                            style: TextButton.styleFrom(
                                padding: EdgeInsets.zero, minimumSize: const Size(0, 32), alignment: Alignment.centerLeft),
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                                builder: (_) => OnlineReaderScreen(onlineId: item.onlineId!, title: item.title))),
                            icon: const Icon(Icons.menu_book, size: 18),
                            label: Text(context.tr('read_free')),
                          ),
                      ],
                    ),
                  ),
                  added
                      ? Tooltip(
                          message: context.tr('already_in_library'),
                          child: const Icon(Icons.check_circle, color: Colors.green),
                        )
                      : IconButton.filledTonal(
                          tooltip: context.tr('add_to_library'),
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            context.read<LibraryCubit>().addBook(item.toBook());
                            showSnack(context, 'added_to_library');
                          },
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

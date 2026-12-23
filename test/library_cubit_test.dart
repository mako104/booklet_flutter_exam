import 'dart:async';

import 'package:booklet_exam/cubit/library/library_cubit.dart';
import 'package:booklet_exam/cubit/library/library_state.dart';
import 'package:booklet_exam/models/book.dart';
import 'package:booklet_exam/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeBooksRepository repo;
  late LibraryCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = PreferencesService(await SharedPreferences.getInstance());
    repo = FakeBooksRepository();
    cubit = LibraryCubit(repo, prefs);
  });

  tearDown(() => cubit.close());

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  test('bind loads books from the stream', () async {
    cubit.bind('u1');
    expect(cubit.state.status, LoadStatus.loading);
    repo.controller.add([makeBook('1', 'Dune'), makeBook('2', 'Emma')]);
    await pump();
    expect(cubit.state.status, LoadStatus.success);
    expect(cubit.state.books.length, 2);
  });

  test('search, tag and favorites filters are combined', () async {
    cubit.bind('u1');
    repo.controller.add([
      makeBook('1', 'Dune', tag: BookTag.hobby, fav: true),
      makeBook('2', 'Dune Messiah', tag: BookTag.work),
      makeBook('3', 'Emma', tag: BookTag.hobby),
    ]);
    await pump();
    cubit.setQuery('dune');
    expect(cubit.state.filtered.map((b) => b.id), containsAll(['1', '2']));
    cubit.setTag(BookTag.hobby);
    expect(cubit.state.filtered.map((b) => b.id), ['1']);
    cubit.clearFilters();
    cubit.toggleFavoritesOnly();
    expect(cubit.state.filtered.map((b) => b.id), ['1']);
  });

  test('toggleFavorite writes inverted flag', () async {
    cubit.bind('u1');
    final book = makeBook('1', 'Dune');
    await cubit.toggleFavorite(book);
    expect(repo.updated.single.isFavorite, isTrue);
  });

  test('setProgress updates status through repository', () async {
    cubit.bind('u1');
    await cubit.setProgress(makeBook('1', 'Dune', total: 100), 100);
    expect(repo.updated.single.status, ReadingStatus.completed);
  });

  test('stream error produces failure state and retry resubscribes', () async {
    cubit.bind('u1');
    repo.controller.addError(StateError('boom'));
    await pump();
    expect(cubit.state.status, LoadStatus.failure);
    expect(cubit.state.errorKey, isNotNull);
    cubit.retry();
    expect(cubit.state.status, LoadStatus.loading);
    repo.controller.add([makeBook('1', 'Dune')]);
    await pump();
    expect(cubit.state.status, LoadStatus.success);
  });

  test('repository failure is reported as one-shot action error', () async {
    cubit.bind('u1');
    repo.failWith = StateError('x');
    await cubit.addBook(makeBook('', 'New'));
    expect(cubit.state.actionErrorKey, 'err_unknown');
    expect(cubit.state.actionErrorId, 1);
  });

  test('sort selection is persisted', () async {
    await cubit.setSort(LibrarySort.titleAsc);
    final prefs = PreferencesService(await SharedPreferences.getInstance());
    expect(prefs.librarySort, 'titleAsc');
  });
}

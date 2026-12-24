import 'package:booklet_exam/cubit/catalog/catalog_cubit.dart';
import 'package:booklet_exam/models/catalog_book.dart';
import 'package:booklet_exam/models/dto/open_library_dto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeCatalogRepository repo;
  late CatalogCubit cubit;

  setUp(() {
    repo = FakeCatalogRepository();
    cubit = CatalogCubit(repo);
  });

  tearDown(() => cubit.close());

  test('initial state before any search', () => expect(cubit.state.status, CatalogStatus.initial));

  test('empty query does not call API', () async {
    await cubit.search('   ');
    expect(repo.calls, 0);
    expect(cubit.state.status, CatalogStatus.initial);
  });

  test('successful search returns results', () async {
    repo.result = const [CatalogBook(key: '/w/1', title: 'Dune', author: 'Frank Herbert')];
    await cubit.search('dune');
    expect(cubit.state.status, CatalogStatus.success);
    expect(cubit.state.results.single.title, 'Dune');
  });

  test('empty response gives empty state', () async {
    repo.result = const [];
    await cubit.search('zzzzzz');
    expect(cubit.state.status, CatalogStatus.empty);
  });

  test('network error gives failure and retry recovers', () async {
    repo.failWith = DioException(requestOptions: RequestOptions(path: '/'), type: DioExceptionType.connectionError);
    await cubit.search('dune');
    expect(cubit.state.status, CatalogStatus.failure);
    expect(cubit.state.errorKey, 'err_network');
    repo.failWith = null;
    repo.result = const [CatalogBook(key: '/w/1', title: 'Dune')];
    await cubit.retry();
    expect(cubit.state.status, CatalogStatus.success);
  });

  test('DTO parsing maps Open Library JSON to domain model', () {
    final r = OpenLibrarySearchResponse.fromJson({
      'numFound': 1,
      'docs': [
        {
          'key': '/works/OL1W',
          'title': 'Dune',
          'author_name': ['Frank Herbert'],
          'first_publish_year': 1965,
          'number_of_pages_median': 412,
          'cover_i': 123,
        }
      ],
    });
    final b = r.docs.single.toDomain();
    expect(b.author, 'Frank Herbert');
    expect(b.pages, 412);
    expect(b.coverUrl, 'https://covers.openlibrary.org/b/id/123-M.jpg');
  });

  test('only public-domain books with archive id are readable online', () {
    OpenLibraryDoc doc(Map<String, dynamic> extra) =>
        OpenLibraryDoc.fromJson({'key': '/w/1', 'title': 'T', ...extra});
    expect(doc({'ebook_access': 'public', 'ia': ['dune00herb']}).toDomain().onlineId, 'dune00herb');
    expect(doc({'ebook_access': 'borrowable', 'ia': ['x']}).toDomain().isFreeToRead, isFalse);
    expect(doc({'ebook_access': 'public'}).toDomain().isFreeToRead, isFalse);
    expect(doc({'ebook_access': 'public', 'ia': ['abc']}).toDomain().toBook().onlineId, 'abc');
  });
}

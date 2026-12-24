import '../models/catalog_book.dart';
import '../services/api/open_library_api.dart';

abstract class CatalogRepository {
  Future<List<CatalogBook>> search(String query);
}

/// Каталог книг поверх Retrofit-клиента Open Library.
class ApiCatalogRepository implements CatalogRepository {
  ApiCatalogRepository(this._api);

  final OpenLibraryApi _api;

  static const _fields = 'key,title,author_name,first_publish_year,number_of_pages_median,cover_i,ia,ebook_access';

  @override
  Future<List<CatalogBook>> search(String query) async {
    final response = await _api.search(query.trim(), 40, _fields);
    return response.docs.where((d) => d.title.isNotEmpty).map((d) => d.toDomain()).toList();
  }
}

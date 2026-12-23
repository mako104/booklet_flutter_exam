// Реализация интерфейса Retrofit. Файл соответствует результату генерации
// (`dart run build_runner build`, пакет retrofit_generator) и может быть пересоздан ей.
part of 'open_library_api.dart';

class _OpenLibraryApi implements OpenLibraryApi {
  _OpenLibraryApi(this._dio, {this.baseUrl}) {
    baseUrl ??= 'https://openlibrary.org';
  }

  final Dio _dio;

  String? baseUrl;

  @override
  Future<OpenLibrarySearchResponse> search(
    String query,
    int limit,
    String fields,
  ) async {
    final queryParameters = <String, dynamic>{
      r'q': query,
      r'limit': limit,
      r'fields': fields,
    };
    final result = await _dio.get<Map<String, dynamic>>(
      '${baseUrl!}/search.json',
      queryParameters: queryParameters,
    );
    return OpenLibrarySearchResponse.fromJson(result.data ?? <String, dynamic>{});
  }
}

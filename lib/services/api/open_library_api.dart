import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../models/dto/open_library_dto.dart';

part 'open_library_api.g.dart';

/// Retrofit-описание Open Library Search API (бесплатный открытый API, ключ не нужен).
/// Документация: https://openlibrary.org/dev/docs/api/search
@RestApi(baseUrl: 'https://openlibrary.org')
abstract class OpenLibraryApi {
  factory OpenLibraryApi(Dio dio, {String? baseUrl}) = _OpenLibraryApi;

  @GET('/search.json')
  Future<OpenLibrarySearchResponse> search(
    @Query('q') String query,
    @Query('limit') int limit,
    @Query('fields') String fields,
  );
}

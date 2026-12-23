import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_mapper.dart';
import '../../models/catalog_book.dart';
import '../../repositories/catalog_repository.dart';

enum CatalogStatus { initial, loading, success, empty, failure }

class CatalogState extends Equatable {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.query = '',
    this.results = const [],
    this.errorKey,
  });

  final CatalogStatus status;
  final String query;
  final List<CatalogBook> results;
  final String? errorKey;

  @override
  List<Object?> get props => [status, query, results, errorKey];
}

/// Поиск в онлайн-каталоге (Open Library через Retrofit/Dio):
/// состояния — загрузка, успех, пустой ответ, ошибка с повтором.
class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repo) : super(const CatalogState());

  final CatalogRepository _repo;
  int _requestId = 0;

  Future<void> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      emit(const CatalogState());
      return;
    }
    final id = ++_requestId;
    emit(CatalogState(status: CatalogStatus.loading, query: q));
    try {
      final results = await _repo.search(q);
      if (id != _requestId) return; // устаревший ответ
      emit(CatalogState(
        status: results.isEmpty ? CatalogStatus.empty : CatalogStatus.success,
        query: q,
        results: results,
      ));
    } catch (e) {
      if (id != _requestId) return;
      emit(CatalogState(status: CatalogStatus.failure, query: q, errorKey: mapError(e)));
    }
  }

  /// Повтор последнего запроса после ошибки.
  Future<void> retry() => search(state.query);
}

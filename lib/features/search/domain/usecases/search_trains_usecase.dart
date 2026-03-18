import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:velvet/core/error/failures.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';
import 'package:velvet/features/search/domain/repositories/search_repository.dart';

class SearchTrainsUseCase {
  const SearchTrainsUseCase(this._repository);

  final SearchRepository _repository;

  Future<Either<Failure, List<TrainResult>>> call(SearchTrainsParams params) {
    return _repository.searchTrains(params.query);
  }
}

class SearchTrainsParams extends Equatable {
  const SearchTrainsParams({required this.query});

  final SearchQuery query;

  @override
  List<Object?> get props => [query];
}

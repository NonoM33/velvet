import 'package:dartz/dartz.dart';
import 'package:velvet/core/error/failures.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';
import 'package:velvet/features/search/domain/repositories/search_repository.dart';

class GetRecommendationsUseCase {
  const GetRecommendationsUseCase(this._repository);

  final SearchRepository _repository;

  Future<Either<Failure, List<AIRecommendation>>> call() {
    return _repository.getRecommendations();
  }
}

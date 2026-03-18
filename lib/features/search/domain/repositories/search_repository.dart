import 'package:dartz/dartz.dart';
import 'package:velvet/core/error/failures.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';

abstract class SearchRepository {
  Future<Either<Failure, List<TrainResult>>> searchTrains(SearchQuery query);

  Future<Either<Failure, List<Station>>> searchStations(String query);

  Future<Either<Failure, List<AIRecommendation>>> getRecommendations();
}

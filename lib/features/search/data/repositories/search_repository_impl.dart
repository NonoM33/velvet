import 'package:dartz/dartz.dart';
import 'package:velvet/core/error/failures.dart';
import 'package:velvet/features/search/data/datasources/search_remote_datasource.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';
import 'package:velvet/features/search/domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  SearchRepositoryImpl({required this.remoteDataSource});

  final SearchRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, List<TrainResult>>> searchTrains(
    SearchQuery query,
  ) async {
    try {
      final results = await remoteDataSource.searchTrains(query);
      return Right(results);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Station>>> searchStations(String query) async {
    try {
      final stations = await remoteDataSource.searchStations(query);
      return Right(stations);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AIRecommendation>>> getRecommendations() async {
    try {
      final recs = await remoteDataSource.getRecommendations();
      return Right(recs);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

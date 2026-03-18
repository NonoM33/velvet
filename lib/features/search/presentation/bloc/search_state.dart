part of 'search_bloc.dart';

sealed class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

final class SearchInitial extends SearchState {
  const SearchInitial();
}

final class SearchLoading extends SearchState {
  const SearchLoading();
}

final class SearchLoaded extends SearchState {
  const SearchLoaded({
    required this.results,
    required this.query,
  });

  final List<TrainResult> results;
  final SearchQuery query;

  @override
  List<Object?> get props => [results, query];
}

final class SearchError extends SearchState {
  const SearchError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

final class StationsLoading extends SearchState {
  const StationsLoading({required this.field});

  final String field;

  @override
  List<Object?> get props => [field];
}

final class StationsLoaded extends SearchState {
  const StationsLoaded({required this.stations, required this.field});

  final List<Station> stations;
  final String field;

  @override
  List<Object?> get props => [stations, field];
}

final class RecommendationsLoading extends SearchState {
  const RecommendationsLoading();
}

final class RecommendationsLoaded extends SearchState {
  const RecommendationsLoaded({required this.recommendations});

  final List<AIRecommendation> recommendations;

  @override
  List<Object?> get props => [recommendations];
}

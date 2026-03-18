part of 'search_bloc.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

final class SearchRequested extends SearchEvent {
  const SearchRequested({required this.query});

  final SearchQuery query;

  @override
  List<Object?> get props => [query];
}

/// [field] is either 'departure' or 'arrival'
final class StationQueryChanged extends SearchEvent {
  const StationQueryChanged({required this.query, required this.field});

  final String query;
  final String field;

  @override
  List<Object?> get props => [query, field];
}

final class RecommendationsRequested extends SearchEvent {
  const RecommendationsRequested();
}

final class SearchReset extends SearchEvent {
  const SearchReset();
}

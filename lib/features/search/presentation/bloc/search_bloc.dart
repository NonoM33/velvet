import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';
import 'package:velvet/features/search/domain/usecases/get_recommendations_usecase.dart';
import 'package:velvet/features/search/domain/usecases/search_trains_usecase.dart';
import 'package:velvet/features/search/domain/repositories/search_repository.dart';

part 'search_event.dart';
part 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({
    required this.searchTrainsUseCase,
    required this.getRecommendationsUseCase,
    required this.repository,
  }) : super(const SearchInitial()) {
    on<SearchRequested>(_onSearchRequested);
    on<StationQueryChanged>(_onStationQueryChanged);
    on<RecommendationsRequested>(_onRecommendationsRequested);
    on<SearchReset>(_onSearchReset);
  }

  final SearchTrainsUseCase searchTrainsUseCase;
  final GetRecommendationsUseCase getRecommendationsUseCase;
  final SearchRepository repository;

  Future<void> _onSearchRequested(
    SearchRequested event,
    Emitter<SearchState> emit,
  ) async {
    emit(const SearchLoading());

    final result = await searchTrainsUseCase(
      SearchTrainsParams(query: event.query),
    );

    result.fold(
      (failure) => emit(SearchError(message: failure.message)),
      (trains) => emit(SearchLoaded(results: trains, query: event.query)),
    );
  }

  Future<void> _onStationQueryChanged(
    StationQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    emit(StationsLoading(field: event.field));

    final result = await repository.searchStations(event.query);

    result.fold(
      (failure) => emit(SearchError(message: failure.message)),
      (stations) => emit(StationsLoaded(stations: stations, field: event.field)),
    );
  }

  Future<void> _onRecommendationsRequested(
    RecommendationsRequested event,
    Emitter<SearchState> emit,
  ) async {
    emit(const RecommendationsLoading());

    final result = await getRecommendationsUseCase();

    result.fold(
      (failure) => emit(SearchError(message: failure.message)),
      (recs) => emit(RecommendationsLoaded(recommendations: recs)),
    );
  }

  void _onSearchReset(SearchReset event, Emitter<SearchState> emit) {
    emit(const SearchInitial());
  }
}

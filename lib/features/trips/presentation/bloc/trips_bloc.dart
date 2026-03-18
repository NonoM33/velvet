import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velvet/features/trips/data/datasources/trips_datasource.dart';
import 'package:velvet/features/trips/presentation/bloc/trips_event.dart';
import 'package:velvet/features/trips/presentation/bloc/trips_state.dart';

class TripsBloc extends Bloc<TripsEvent, TripsState> {
  TripsBloc({required TripsDatasource datasource})
      : _datasource = datasource,
        super(const TripsInitial()) {
    on<TripsLoadRequested>(_onLoadRequested);
  }

  final TripsDatasource _datasource;

  Future<void> _onLoadRequested(
    TripsLoadRequested event,
    Emitter<TripsState> emit,
  ) async {
    emit(const TripsLoading());
    try {
      final trips = await _datasource.getTrips();
      emit(TripsLoaded(trips: trips));
    } catch (e) {
      emit(TripsError(message: e.toString()));
    }
  }
}

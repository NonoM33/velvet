import 'package:equatable/equatable.dart';
import 'package:velvet/features/trips/domain/entities/trip.dart';

abstract class TripsState extends Equatable {
  const TripsState();
  @override
  List<Object?> get props => [];
}

class TripsInitial extends TripsState {
  const TripsInitial();
}

class TripsLoading extends TripsState {
  const TripsLoading();
}

class TripsLoaded extends TripsState {
  const TripsLoaded({required this.trips});
  final List<Trip> trips;

  List<Trip> get upcoming => trips.where((t) => t.isUpcoming).toList()
    ..sort((a, b) => a.departureTime.compareTo(b.departureTime));

  List<Trip> get past => trips.where((t) => !t.isUpcoming).toList()
    ..sort((a, b) => b.departureTime.compareTo(a.departureTime));

  @override
  List<Object?> get props => [trips];
}

class TripsError extends TripsState {
  const TripsError({required this.message});
  final String message;
  @override
  List<Object?> get props => [message];
}

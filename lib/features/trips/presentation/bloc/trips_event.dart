import 'package:equatable/equatable.dart';

abstract class TripsEvent extends Equatable {
  const TripsEvent();
  @override
  List<Object?> get props => [];
}

class TripsLoadRequested extends TripsEvent {
  const TripsLoadRequested();
}

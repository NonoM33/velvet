part of 'booking_bloc.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

/// Kicked off when the user enters the seat-selection flow for a given train.
class SeatSelectionStarted extends BookingEvent {
  const SeatSelectionStarted({required this.trainId});

  final String trainId;

  @override
  List<Object?> get props => [trainId];
}

/// User tapped a specific seat in the wagon map.
class SeatSelected extends BookingEvent {
  const SeatSelected({required this.seat});

  final Seat seat;

  @override
  List<Object?> get props => [seat];
}

/// User switched to a different wagon tab.
class WagonChanged extends BookingEvent {
  const WagonChanged({required this.wagonIndex});

  final int wagonIndex;

  @override
  List<Object?> get props => [wagonIndex];
}

/// Seat filter toggled.
class SeatFilterToggled extends BookingEvent {
  const SeatFilterToggled({required this.filter});

  final SeatFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// User confirmed seat and wants to proceed.
class BookingConfirmed extends BookingEvent {
  const BookingConfirmed();
}

/// User submitted payment and booking should be created.
class PaymentSubmitted extends BookingEvent {
  const PaymentSubmitted();
}

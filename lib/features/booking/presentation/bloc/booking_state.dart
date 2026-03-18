part of 'booking_bloc.dart';

enum SeatFilter { window, aisle, usb }

abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {
  const BookingInitial();
}

class WagonMapLoading extends BookingState {
  const WagonMapLoading();
}

class WagonMapLoaded extends BookingState {
  const WagonMapLoaded({
    required this.trainId,
    required this.wagons,
    required this.selectedWagon,
    this.selectedSeat,
    this.activeFilters = const {},
  });

  final String trainId;
  final List<List<Seat>> wagons;
  final int selectedWagon;
  final Seat? selectedSeat;
  final Set<SeatFilter> activeFilters;

  List<Seat> get currentWagonSeats => wagons[selectedWagon];

  bool seatMatchesFilters(Seat seat) {
    if (activeFilters.isEmpty) return true;
    if (activeFilters.contains(SeatFilter.window) && !seat.isWindow) {
      return false;
    }
    if (activeFilters.contains(SeatFilter.aisle) && seat.isWindow) {
      return false;
    }
    if (activeFilters.contains(SeatFilter.usb) && !seat.hasUSB) {
      return false;
    }
    return true;
  }

  WagonMapLoaded copyWith({
    String? trainId,
    List<List<Seat>>? wagons,
    int? selectedWagon,
    Seat? selectedSeat,
    bool clearSeat = false,
    Set<SeatFilter>? activeFilters,
  }) {
    return WagonMapLoaded(
      trainId: trainId ?? this.trainId,
      wagons: wagons ?? this.wagons,
      selectedWagon: selectedWagon ?? this.selectedWagon,
      selectedSeat: clearSeat ? null : (selectedSeat ?? this.selectedSeat),
      activeFilters: activeFilters ?? this.activeFilters,
    );
  }

  @override
  List<Object?> get props => [
        trainId,
        wagons,
        selectedWagon,
        selectedSeat,
        activeFilters,
      ];
}

class BookingInProgress extends BookingState {
  const BookingInProgress({required this.pendingSeat, required this.trainId});

  final Seat pendingSeat;
  final String trainId;

  @override
  List<Object?> get props => [pendingSeat, trainId];
}

class BookingSuccess extends BookingState {
  const BookingSuccess({required this.booking});

  final Booking booking;

  @override
  List<Object?> get props => [booking];
}

class BookingError extends BookingState {
  const BookingError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:velvet/features/booking/data/datasources/booking_remote_datasource.dart';
import 'package:velvet/features/booking/domain/entities/booking.dart';

part 'booking_event.dart';
part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc({BookingRemoteDataSource? dataSource})
      : _dataSource = dataSource ?? BookingRemoteDataSource(),
        super(const BookingInitial()) {
    on<SeatSelectionStarted>(_onSeatSelectionStarted);
    on<SeatSelected>(_onSeatSelected);
    on<WagonChanged>(_onWagonChanged);
    on<SeatFilterToggled>(_onSeatFilterToggled);
    on<BookingConfirmed>(_onBookingConfirmed);
    on<PaymentSubmitted>(_onPaymentSubmitted);
  }

  final BookingRemoteDataSource _dataSource;

  Future<void> _onSeatSelectionStarted(
    SeatSelectionStarted event,
    Emitter<BookingState> emit,
  ) async {
    emit(const WagonMapLoading());
    try {
      final wagons = await _dataSource.getWagonMap(event.trainId);

      // Auto-select the AI-suggested seat and jump to its wagon
      Seat? habitualSeat;
      int habitualWagon = 0;
      outer:
      for (int wi = 0; wi < wagons.length; wi++) {
        for (final seat in wagons[wi]) {
          if (seat.isAISuggested && !seat.isOccupied) {
            habitualSeat = seat;
            habitualWagon = wi;
            break outer;
          }
        }
      }

      emit(
        WagonMapLoaded(
          trainId: event.trainId,
          wagons: wagons,
          selectedWagon: habitualWagon,
          selectedSeat: habitualSeat,
        ),
      );
    } catch (e) {
      emit(BookingError(message: 'Impossible de charger le plan du train.'));
    }
  }

  void _onSeatSelected(
    SeatSelected event,
    Emitter<BookingState> emit,
  ) {
    final current = state;
    if (current is! WagonMapLoaded) return;
    if (event.seat.isOccupied) return;

    // Toggle: tapping the already-selected seat deselects it
    if (current.selectedSeat == event.seat) {
      emit(current.copyWith(clearSeat: true));
    } else {
      emit(current.copyWith(selectedSeat: event.seat));
    }
  }

  void _onWagonChanged(
    WagonChanged event,
    Emitter<BookingState> emit,
  ) {
    final current = state;
    if (current is! WagonMapLoaded) return;
    emit(current.copyWith(selectedWagon: event.wagonIndex));
  }

  void _onSeatFilterToggled(
    SeatFilterToggled event,
    Emitter<BookingState> emit,
  ) {
    final current = state;
    if (current is! WagonMapLoaded) return;

    final filters = Set<SeatFilter>.from(current.activeFilters);
    if (filters.contains(event.filter)) {
      filters.remove(event.filter);
    } else {
      // Window and aisle are mutually exclusive
      if (event.filter == SeatFilter.window) {
        filters.remove(SeatFilter.aisle);
      } else if (event.filter == SeatFilter.aisle) {
        filters.remove(SeatFilter.window);
      }
      filters.add(event.filter);
    }

    emit(current.copyWith(activeFilters: filters));
  }

  void _onBookingConfirmed(
    BookingConfirmed event,
    Emitter<BookingState> emit,
  ) {
    final current = state;
    if (current is! WagonMapLoaded) return;
    if (current.selectedSeat == null) return;

    emit(
      BookingInProgress(
        pendingSeat: current.selectedSeat!,
        trainId: current.trainId,
      ),
    );
  }

  Future<void> _onPaymentSubmitted(
    PaymentSubmitted event,
    Emitter<BookingState> emit,
  ) async {
    final current = state;
    if (current is! BookingInProgress) return;

    try {
      final booking = await _dataSource.createBooking(
        trainId: current.trainId,
        seat: current.pendingSeat,
      );
      emit(BookingSuccess(booking: booking));
    } catch (e) {
      emit(const BookingError(message: 'Erreur lors du paiement. Réessayez.'));
    }
  }
}

import 'dart:math';

import 'package:uuid/uuid.dart';
import 'package:velvet/features/booking/domain/entities/booking.dart';

class BookingRemoteDataSource {
  BookingRemoteDataSource();

  static const _uuid = Uuid();
  static final _rng = Random(42);

  /// Returns 5 wagons, each with 60 seats (15 rows × 4 seats).
  /// ~40% of seats are occupied. Seat 12A in wagon 2 is AI-suggested.
  Future<List<List<Seat>>> getWagonMap(String trainId) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final wagons = <List<Seat>>[];

    for (var w = 1; w <= 5; w++) {
      final seats = <Seat>[];
      final isFirstClass = w <= 1;

      for (var row = 1; row <= 15; row++) {
        for (final col in ['A', 'B', 'C', 'D']) {
          final seatNumber = '${row.toString().padLeft(2, '0')}$col';
          final isWindow = col == 'A' || col == 'D';
          final isOccupied = _rng.nextDouble() < 0.40;
          final isAISuggested = w == 2 && seatNumber == '12A';

          seats.add(
            Seat(
              wagon: w,
              seatNumber: seatNumber,
              type: isFirstClass ? SeatType.first : SeatType.second,
              isWindow: isWindow,
              isQuiet: row <= 5,
              hasUSB: isFirstClass || row <= 8,
              isOccupied: isAISuggested ? false : isOccupied,
              isAISuggested: isAISuggested,
            ),
          );
        }
      }

      wagons.add(seats);
    }

    return wagons;
  }

  /// Creates a booking and returns a confirmed [Booking].
  Future<Booking> createBooking({
    required String trainId,
    required Seat seat,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 1));

    final now = DateTime.now();
    final departure = DateTime(2026, 3, 18, 7, 15);
    final arrival = DateTime(2026, 3, 18, 9, 25);

    return Booking(
      id: _uuid.v4(),
      trainId: trainId,
      trainNumber: 'TGV 8543',
      departureTime: departure,
      arrivalTime: arrival,
      departureStation: 'Paris Montparnasse',
      arrivalStation: 'Bordeaux Saint-Jean',
      selectedSeat: seat,
      price: seat.type == SeatType.first ? 89.00 : 45.00,
      status: BookingStatus.confirmed,
      qrCode: 'V-${_uuid.v4().substring(0, 8).toUpperCase()}',
      createdAt: now,
    );
  }
}

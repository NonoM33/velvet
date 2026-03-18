import 'package:velvet/features/trips/domain/entities/trip.dart';

abstract class TripsDatasource {
  Future<List<Trip>> getTrips();
}

class TripsMockDatasource implements TripsDatasource {
  @override
  Future<List<Trip>> getTrips() async {
    await Future.delayed(const Duration(milliseconds: 600));

    final now = DateTime.now();

    return [
      // ── Upcoming trips ────────────────────────────────────────────────────
      Trip(
        id: 'TRP-2026-001',
        trainNumber: 'TGV 8545',
        departureTime: now.add(const Duration(hours: 2, minutes: 30)),
        arrivalTime: now.add(const Duration(hours: 4, minutes: 40)),
        departureStation: 'Paris Montparnasse',
        arrivalStation: 'Bordeaux Saint-Jean',
        seatNumber: '12A',
        wagon: 2,
        price: 89.00,
        status: TripStatus.confirmed,
        isUpcoming: true,
        qrCodeData: 'VELVET|TRP-2026-001|TGV8545|12A|2026-03-18',
      ),
      Trip(
        id: 'TRP-2026-002',
        trainNumber: 'TGV 6217',
        departureTime: DateTime(now.year, now.month, now.day + 3, 14, 22),
        arrivalTime: DateTime(now.year, now.month, now.day + 3, 16, 58),
        departureStation: 'Paris Gare de Lyon',
        arrivalStation: 'Lyon Part-Dieu',
        seatNumber: '4B',
        wagon: 5,
        price: 55.00,
        status: TripStatus.confirmed,
        isUpcoming: true,
        qrCodeData: 'VELVET|TRP-2026-002|TGV6217|4B|2026-03-21',
      ),

      // ── Past trips ────────────────────────────────────────────────────────
      Trip(
        id: 'TRP-2026-003',
        trainNumber: 'TGV 5401',
        departureTime: DateTime(now.year, now.month, now.day - 7, 7, 15),
        arrivalTime: DateTime(now.year, now.month, now.day - 7, 10, 48),
        departureStation: 'Paris Montparnasse',
        arrivalStation: 'Nantes',
        seatNumber: '22C',
        wagon: 3,
        price: 45.00,
        status: TripStatus.completed,
        isUpcoming: false,
        qrCodeData: 'VELVET|TRP-2026-003|TGV5401|22C|2026-03-11',
      ),
      Trip(
        id: 'TRP-2026-004',
        trainNumber: 'TGV 9812',
        departureTime: DateTime(now.year, now.month, now.day - 14, 11, 40),
        arrivalTime: DateTime(now.year, now.month, now.day - 14, 14, 12),
        departureStation: 'Lyon Part-Dieu',
        arrivalStation: 'Marseille Saint-Charles',
        seatNumber: '8F',
        wagon: 1,
        price: 67.50,
        status: TripStatus.completed,
        isUpcoming: false,
        qrCodeData: 'VELVET|TRP-2026-004|TGV9812|8F|2026-03-04',
      ),
      Trip(
        id: 'TRP-2026-005',
        trainNumber: 'TGV 3307',
        departureTime: DateTime(now.year, now.month, now.day - 28, 16, 05),
        arrivalTime: DateTime(now.year, now.month, now.day - 28, 18, 43),
        departureStation: 'Paris Nord',
        arrivalStation: 'Lille Europe',
        seatNumber: '31D',
        wagon: 4,
        price: 38.00,
        status: TripStatus.completed,
        isUpcoming: false,
        qrCodeData: 'VELVET|TRP-2026-005|TGV3307|31D|2026-02-19',
      ),
    ];
  }
}

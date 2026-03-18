import 'package:equatable/equatable.dart';

enum BookingStatus { confirmed, pending, cancelled, completed }

enum SeatType { first, second }

class Seat extends Equatable {
  const Seat({
    required this.wagon,
    required this.seatNumber,
    required this.type,
    required this.isWindow,
    required this.isQuiet,
    required this.hasUSB,
    required this.isOccupied,
    this.isAISuggested = false,
  });

  final int wagon;

  /// e.g. "12A", "05B"
  final String seatNumber;
  final SeatType type;
  final bool isWindow;
  final bool isQuiet;
  final bool hasUSB;
  final bool isOccupied;
  final bool isAISuggested;

  Seat copyWith({
    int? wagon,
    String? seatNumber,
    SeatType? type,
    bool? isWindow,
    bool? isQuiet,
    bool? hasUSB,
    bool? isOccupied,
    bool? isAISuggested,
  }) {
    return Seat(
      wagon: wagon ?? this.wagon,
      seatNumber: seatNumber ?? this.seatNumber,
      type: type ?? this.type,
      isWindow: isWindow ?? this.isWindow,
      isQuiet: isQuiet ?? this.isQuiet,
      hasUSB: hasUSB ?? this.hasUSB,
      isOccupied: isOccupied ?? this.isOccupied,
      isAISuggested: isAISuggested ?? this.isAISuggested,
    );
  }

  @override
  List<Object?> get props => [
        wagon,
        seatNumber,
        type,
        isWindow,
        isQuiet,
        hasUSB,
        isOccupied,
        isAISuggested,
      ];
}

class Booking extends Equatable {
  const Booking({
    required this.id,
    required this.trainId,
    required this.trainNumber,
    required this.departureTime,
    required this.arrivalTime,
    required this.departureStation,
    required this.arrivalStation,
    required this.selectedSeat,
    required this.price,
    required this.status,
    required this.createdAt,
    this.qrCode,
  });

  final String id;
  final String trainId;
  final String trainNumber;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final String departureStation;
  final String arrivalStation;
  final Seat selectedSeat;
  final double price;
  final BookingStatus status;
  final String? qrCode;
  final DateTime createdAt;

  Duration get travelDuration => arrivalTime.difference(departureTime);

  String get bookingReference {
    final year = createdAt.year;
    final trainNum = trainNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final seat = selectedSeat.seatNumber.replaceAll(' ', '');
    return 'V-$year-$trainNum-$seat';
  }

  @override
  List<Object?> get props => [
        id,
        trainId,
        trainNumber,
        departureTime,
        arrivalTime,
        departureStation,
        arrivalStation,
        selectedSeat,
        price,
        status,
        qrCode,
        createdAt,
      ];
}

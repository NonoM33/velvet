import 'package:equatable/equatable.dart';

enum TripStatus { confirmed, delayed, cancelled, completed }

extension TripStatusExtension on TripStatus {
  String get label {
    switch (this) {
      case TripStatus.confirmed:
        return 'Confirmé';
      case TripStatus.delayed:
        return 'Retardé';
      case TripStatus.cancelled:
        return 'Annulé';
      case TripStatus.completed:
        return 'Terminé';
    }
  }
}

class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.trainNumber,
    required this.departureTime,
    required this.arrivalTime,
    required this.departureStation,
    required this.arrivalStation,
    required this.seatNumber,
    required this.wagon,
    required this.price,
    required this.status,
    required this.isUpcoming,
    required this.qrCodeData,
  });

  final String id;
  final String trainNumber;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final String departureStation;
  final String arrivalStation;
  final String seatNumber;
  final int wagon;
  final double price;
  final TripStatus status;
  final bool isUpcoming;
  final String qrCodeData;

  Duration get duration => arrivalTime.difference(departureTime);

  @override
  List<Object?> get props => [
        id,
        trainNumber,
        departureTime,
        arrivalTime,
        departureStation,
        arrivalStation,
        seatNumber,
        wagon,
        price,
        status,
        isUpcoming,
        qrCodeData,
      ];
}

import 'package:equatable/equatable.dart';

enum WifiStatus { excellent, good, weak, unavailable }

extension WifiStatusExtension on WifiStatus {
  String get label {
    switch (this) {
      case WifiStatus.excellent:
        return 'Excellent';
      case WifiStatus.good:
        return 'Bon';
      case WifiStatus.weak:
        return 'Faible';
      case WifiStatus.unavailable:
        return 'Indisponible';
    }
  }
}

class WagonCrowd extends Equatable {
  const WagonCrowd({required this.wagon, required this.occupancyRate});
  final int wagon;
  final double occupancyRate;

  @override
  List<Object?> get props => [wagon, occupancyRate];
}

class LiveJourney extends Equatable {
  const LiveJourney({
    required this.trainId,
    required this.trainNumber,
    required this.departureStation,
    required this.arrivalStation,
    required this.departureTime,
    required this.scheduledArrival,
    required this.progressPercent,
    required this.estimatedArrival,
    required this.delayMinutes,
    required this.aiConfidence,
    required this.nextStation,
    required this.wagonCrowds,
    required this.wifiStatus,
    required this.restaurationOpen,
    required this.outletsAvailable,
  });

  final String trainId;
  final String trainNumber;
  final String departureStation;
  final String arrivalStation;
  final DateTime departureTime;
  final DateTime scheduledArrival;
  final double progressPercent;
  final DateTime estimatedArrival;
  final int delayMinutes;
  final double aiConfidence;
  final String nextStation;
  final List<WagonCrowd> wagonCrowds;
  final WifiStatus wifiStatus;
  final bool restaurationOpen;
  final bool outletsAvailable;

  @override
  List<Object?> get props => [
        trainId,
        progressPercent,
        estimatedArrival,
        delayMinutes,
        aiConfidence,
        nextStation,
        wagonCrowds,
        wifiStatus,
      ];
}

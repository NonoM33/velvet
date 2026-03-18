import 'package:equatable/equatable.dart';

enum PriceTrend { rising, falling, stable, lastSeats }

class SearchQuery extends Equatable {
  const SearchQuery({
    required this.departureStation,
    required this.arrivalStation,
    required this.date,
    required this.passengers,
    this.isRoundTrip = false,
    this.returnDate,
  });

  final String departureStation;
  final String arrivalStation;
  final DateTime date;
  final int passengers;
  final bool isRoundTrip;
  final DateTime? returnDate;

  SearchQuery copyWith({
    String? departureStation,
    String? arrivalStation,
    DateTime? date,
    int? passengers,
    bool? isRoundTrip,
    DateTime? returnDate,
  }) {
    return SearchQuery(
      departureStation: departureStation ?? this.departureStation,
      arrivalStation: arrivalStation ?? this.arrivalStation,
      date: date ?? this.date,
      passengers: passengers ?? this.passengers,
      isRoundTrip: isRoundTrip ?? this.isRoundTrip,
      returnDate: returnDate ?? this.returnDate,
    );
  }

  @override
  List<Object?> get props => [
        departureStation,
        arrivalStation,
        date,
        passengers,
        isRoundTrip,
        returnDate,
      ];
}

class Station extends Equatable {
  const Station({
    required this.id,
    required this.name,
    required this.city,
    required this.code,
  });

  final String id;
  final String name;
  final String city;
  final String code;

  @override
  List<Object?> get props => [id, name, city, code];
}

class TrainResult extends Equatable {
  const TrainResult({
    required this.id,
    required this.trainNumber,
    required this.departureTime,
    required this.arrivalTime,
    required this.departureStation,
    required this.arrivalStation,
    required this.price,
    required this.availableSeats,
    required this.punctualityScore,
    required this.isAIRecommended,
    required this.availabilityLabel,
    this.priceTrend = PriceTrend.stable,
  });

  final String id;
  final String trainNumber;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final String departureStation;
  final String arrivalStation;
  final double price;
  final int availableSeats;
  final double punctualityScore;
  final bool isAIRecommended;
  final String availabilityLabel;
  final PriceTrend priceTrend;

  Duration get travelDuration => arrivalTime.difference(departureTime);

  @override
  List<Object?> get props => [
        id,
        trainNumber,
        departureTime,
        arrivalTime,
        departureStation,
        arrivalStation,
        price,
        availableSeats,
        punctualityScore,
        isAIRecommended,
        availabilityLabel,
        priceTrend,
      ];
}

class AIRecommendation extends Equatable {
  const AIRecommendation({
    required this.id,
    required this.departureStation,
    required this.arrivalStation,
    required this.label,
    required this.reason,
    required this.lowestPrice,
    required this.suggestedDate,
  });

  final String id;
  final String departureStation;
  final String arrivalStation;

  /// Display label e.g. "Paris → Bordeaux"
  final String label;

  /// AI rationale e.g. "Basé sur vos voyages du vendredi"
  final String reason;
  final double lowestPrice;
  final DateTime suggestedDate;

  @override
  List<Object?> get props => [
        id,
        departureStation,
        arrivalStation,
        label,
        reason,
        lowestPrice,
        suggestedDate,
      ];
}

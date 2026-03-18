import 'dart:math';

import 'package:velvet/features/search/data/datasources/navitia_api_service.dart';
import 'package:velvet/features/search/domain/entities/train_search.dart';

class SearchRemoteDataSource {
  SearchRemoteDataSource() : _navitia = NavitiaApiService();

  final NavitiaApiService _navitia;

  // ── Station name → NAVITIA stop_area ID mapping ───────────────────────────

  static const _stationIds = <String, String>{
    'paris montparnasse': 'stop_area:SNCF:87391003',
    'bordeaux saint-jean': 'stop_area:SNCF:87581009',
    'nantes': 'stop_area:SNCF:87481002',
    'rennes': 'stop_area:SNCF:87471003',
    'angers saint-laud': 'stop_area:SNCF:87484006',
    'poitiers': 'stop_area:SNCF:87583088',
  };

  // ── Static station catalogue (fallback) ───────────────────────────────────

  static const List<Station> _stations = [
    Station(
      id: 'par-mtp',
      name: 'Paris Montparnasse',
      city: 'Paris',
      code: 'PAR',
    ),
    Station(
      id: 'bor-sj',
      name: 'Bordeaux Saint-Jean',
      city: 'Bordeaux',
      code: 'BDX',
    ),
    Station(
      id: 'nan-cen',
      name: 'Nantes',
      city: 'Nantes',
      code: 'NAN',
    ),
    Station(
      id: 'ren-vil',
      name: 'Rennes',
      city: 'Rennes',
      code: 'REN',
    ),
    Station(
      id: 'ang-sj',
      name: 'Angers Saint-Laud',
      city: 'Angers',
      code: 'ANG',
    ),
    Station(
      id: 'trs-stp',
      name: 'Tours Saint-Pierre',
      city: 'Tours',
      code: 'TRS',
    ),
    Station(
      id: 'por-vnd',
      name: 'Poitiers',
      city: 'Poitiers',
      code: 'POI',
    ),
    Station(
      id: 'lgr-cen',
      name: 'La Rochelle Ville',
      city: 'La Rochelle',
      code: 'LRO',
    ),
  ];

  // ── Public API ─────────────────────────────────────────────────────────────

  Future<List<TrainResult>> searchTrains(SearchQuery query) async {
    // Resolve stop_area IDs from station names
    final fromId = _resolveId(query.departureStation);
    final toId = _resolveId(query.arrivalStation);

    if (fromId != null && toId != null) {
      try {
        final navitiaJourneys = await _navitia.searchJourneys(
          fromId: fromId,
          toId: toId,
          date: query.date,
          count: 8,
        );

        if (navitiaJourneys.isNotEmpty) {
          return _mapJourneys(
            navitiaJourneys,
            query.departureStation,
            query.arrivalStation,
          );
        }
      } catch (_) {
        // Fall through to mock data
      }
    }

    // Fallback: return mock data
    return _mockTrains(query);
  }

  Future<List<Station>> searchStations(String query) async {
    if (query.trim().isEmpty) return _stations;

    try {
      final navitiaStations = await _navitia.searchStations(query);
      if (navitiaStations.isNotEmpty) {
        return navitiaStations.map(_mapStation).toList();
      }
    } catch (_) {
      // Fall through to local filter
    }

    // Fallback: filter the static catalogue
    final lower = query.toLowerCase();
    return _stations
        .where(
          (s) =>
              s.name.toLowerCase().contains(lower) ||
              s.city.toLowerCase().contains(lower) ||
              s.code.toLowerCase().contains(lower),
        )
        .toList();
  }

  Future<List<AIRecommendation>> getRecommendations() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    // Next Friday
    final daysUntilFriday = (5 - now.weekday + 7) % 7;
    final nextFriday =
        now.add(Duration(days: daysUntilFriday == 0 ? 7 : daysUntilFriday));
    // Next Monday
    final daysUntilMonday = (1 - now.weekday + 7) % 7;
    final nextMonday =
        now.add(Duration(days: daysUntilMonday == 0 ? 7 : daysUntilMonday));

    return [
      AIRecommendation(
        id: 'rec-001',
        departureStation: 'Paris Montparnasse',
        arrivalStation: 'Bordeaux Saint-Jean',
        label: 'Paris → Bordeaux',
        reason: 'Vos voyages du vendredi',
        lowestPrice: 29,
        suggestedDate: nextFriday,
      ),
      AIRecommendation(
        id: 'rec-002',
        departureStation: 'Paris Montparnasse',
        arrivalStation: 'Rennes',
        label: 'Paris → Rennes',
        reason: 'Trajet récurrent détecté',
        lowestPrice: 19,
        suggestedDate: nextMonday,
      ),
      AIRecommendation(
        id: 'rec-003',
        departureStation: 'Bordeaux Saint-Jean',
        arrivalStation: 'Paris Montparnasse',
        label: 'Bordeaux → Paris',
        reason: 'Retour habituel du dimanche',
        lowestPrice: 34,
        suggestedDate: nextFriday.add(const Duration(days: 2)),
      ),
    ];
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Looks up a NAVITIA stop_area ID from a station display name.
  String? _resolveId(String stationName) {
    return _stationIds[stationName.toLowerCase()];
  }

  /// Maps a [NavitiaStation] to the app's [Station] entity.
  Station _mapStation(NavitiaStation ns) {
    // Derive a short code from the first three letters of the name
    final code = ns.name
        .replaceAll(RegExp(r'[^a-zA-Z]'), '')
        .substring(0, min(3, ns.name.replaceAll(RegExp(r'[^a-zA-Z]'), '').length))
        .toUpperCase();

    return Station(
      id: ns.id,
      name: ns.name,
      city: ns.cityName ?? ns.name,
      code: code.isEmpty ? 'N/A' : code,
    );
  }

  /// Maps a list of [NavitiaJourney]s to [TrainResult]s, with mock prices.
  List<TrainResult> _mapJourneys(
    List<NavitiaJourney> journeys,
    String departureStation,
    String arrivalStation,
  ) {
    final prices = journeys.map(_generatePrice).toList();
    final minPrice = prices.reduce(min);
    final minIdx = prices.indexOf(minPrice);

    return List.generate(journeys.length, (i) {
      final j = journeys[i];
      final price = prices[i];
      final seats = _generateSeats(price);

      return TrainResult(
        id: 'nvt-${j.trainNumber}-$i',
        trainNumber: '${j.commercialMode} ${j.trainNumber}',
        departureTime: j.departureTime,
        arrivalTime: j.arrivalTime,
        departureStation: departureStation,
        arrivalStation: arrivalStation,
        price: price,
        availableSeats: seats,
        punctualityScore: _generatePunctuality(j.commercialMode),
        isAIRecommended: i == minIdx,
        availabilityLabel: _availabilityLabel(seats),
        priceTrend: _priceTrend(price, seats),
      );
    });
  }

  /// Generates a realistic mock price (29–89 €) based on departure hour.
  ///
  /// Peak hours (7–9 h, 16–19 h) are more expensive.
  /// A ±20 % random factor is applied.
  double _generatePrice(NavitiaJourney journey) {
    final hour = journey.departureTime.hour;
    double base;
    if (hour >= 7 && hour <= 9) {
      base = 65; // morning peak
    } else if (hour >= 16 && hour <= 19) {
      base = 72; // evening peak
    } else if (hour < 7 || hour >= 21) {
      base = 35; // off-peak
    } else {
      base = 48; // mid-day
    }

    // Deterministic ±20 % variation driven by train number characters
    final seed = journey.trainNumber.codeUnits.fold(0, (a, b) => a + b);
    final rng = Random(seed);
    final factor = 0.80 + rng.nextDouble() * 0.40; // 0.80 – 1.20
    final raw = base * factor;

    // Clamp to 29–89 and round to nearest integer
    return (raw.clamp(29.0, 89.0)).roundToDouble();
  }

  /// Generates a mock available-seat count inversely proportional to price.
  int _generateSeats(double price) {
    // Expensive tickets → fewer seats remaining
    if (price >= 75) return 3 + (price.toInt() % 8);
    if (price >= 55) return 15 + (price.toInt() % 30);
    return 60 + (price.toInt() % 80);
  }

  /// Returns a punctuality score based on commercial mode.
  double _generatePunctuality(String mode) {
    switch (mode.toLowerCase()) {
      case 'tgv':
        return 0.93;
      case 'tgvinouï':
      case 'tgv inoui':
      case 'inouï':
        return 0.95;
      case 'ouigo':
        return 0.90;
      case 'intercités':
      case 'intercites':
        return 0.85;
      default:
        return 0.88;
    }
  }

  /// Returns a French availability label for a seat count.
  String _availabilityLabel(int seats) {
    if (seats <= 5) return 'Dernières places';
    if (seats <= 25) return 'Quelques places';
    return 'Très disponible';
  }

  PriceTrend _priceTrend(double price, int seats) {
    if (seats <= 5) return PriceTrend.lastSeats;
    if (price >= 65) return PriceTrend.rising;
    if (price <= 35) return PriceTrend.falling;
    return PriceTrend.stable;
  }

  // ── Mock fallback ──────────────────────────────────────────────────────────

  List<TrainResult> _mockTrains(SearchQuery query) {
    final base = DateTime(
      query.date.year,
      query.date.month,
      query.date.day,
    );

    return [
      TrainResult(
        id: 'vlt-001',
        trainNumber: 'VLT 6001',
        departureTime: base.copyWith(hour: 7, minute: 15),
        arrivalTime: base.copyWith(hour: 9, minute: 25),
        departureStation: query.departureStation,
        arrivalStation: query.arrivalStation,
        price: 29,
        availableSeats: 142,
        punctualityScore: 0.97,
        isAIRecommended: false,
        availabilityLabel: 'Très disponible',
        priceTrend: PriceTrend.falling,
      ),
      TrainResult(
        id: 'vlt-002',
        trainNumber: 'VLT 6003',
        departureTime: base.copyWith(hour: 8, minute: 30),
        arrivalTime: base.copyWith(hour: 10, minute: 40),
        departureStation: query.departureStation,
        arrivalStation: query.arrivalStation,
        price: 39,
        availableSeats: 88,
        punctualityScore: 0.94,
        isAIRecommended: true,
        availabilityLabel: 'Très disponible',
        priceTrend: PriceTrend.stable,
      ),
      TrainResult(
        id: 'vlt-003',
        trainNumber: 'VLT 6005',
        departureTime: base.copyWith(hour: 10, minute: 0),
        arrivalTime: base.copyWith(hour: 12, minute: 10),
        departureStation: query.departureStation,
        arrivalStation: query.arrivalStation,
        price: 45,
        availableSeats: 54,
        punctualityScore: 0.91,
        isAIRecommended: false,
        availabilityLabel: 'Quelques places',
        priceTrend: PriceTrend.stable,
      ),
      TrainResult(
        id: 'vlt-004',
        trainNumber: 'VLT 6009',
        departureTime: base.copyWith(hour: 12, minute: 15),
        arrivalTime: base.copyWith(hour: 14, minute: 25),
        departureStation: query.departureStation,
        arrivalStation: query.arrivalStation,
        price: 52,
        availableSeats: 21,
        punctualityScore: 0.88,
        isAIRecommended: false,
        availabilityLabel: 'Quelques places',
        priceTrend: PriceTrend.rising,
      ),
      TrainResult(
        id: 'vlt-005',
        trainNumber: 'VLT 6013',
        departureTime: base.copyWith(hour: 14, minute: 30),
        arrivalTime: base.copyWith(hour: 16, minute: 40),
        departureStation: query.departureStation,
        arrivalStation: query.arrivalStation,
        price: 67,
        availableSeats: 8,
        punctualityScore: 0.83,
        isAIRecommended: false,
        availabilityLabel: 'Dernières places',
        priceTrend: PriceTrend.rising,
      ),
      TrainResult(
        id: 'vlt-006',
        trainNumber: 'VLT 6017',
        departureTime: base.copyWith(hour: 17, minute: 0),
        arrivalTime: base.copyWith(hour: 19, minute: 10),
        departureStation: query.departureStation,
        arrivalStation: query.arrivalStation,
        price: 89,
        availableSeats: 3,
        punctualityScore: 0.79,
        isAIRecommended: false,
        availabilityLabel: 'Dernières places',
        priceTrend: PriceTrend.lastSeats,
      ),
    ];
  }
}

extension _DateTimeCopy on DateTime {
  DateTime copyWith({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
  }) {
    return DateTime(
      year ?? this.year,
      month ?? this.month,
      day ?? this.day,
      hour ?? this.hour,
      minute ?? this.minute,
      second ?? this.second,
    );
  }
}

import 'dart:convert';

import 'package:dio/dio.dart';

/// Low-level Navitia API client.
///
/// Uses the `sncf` coverage to fetch French intercity train data.
/// All errors are caught internally — callers receive an empty list on failure.
class NavitiaApiService {
  static const _baseUrl = 'https://api.navitia.io/v1';

  // Sandbox token — replace with your own from navitia.io/inscription/
  static const _token = '3b036afe-0110-4202-b9ed-99718476c2e0';

  late final Dio _dio;

  NavitiaApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Authorization':
              'Basic ${base64Encode(utf8.encode('$_token:'))}',
          'Accept': 'application/json',
        },
      ),
    );
  }

  // ── Station search ──────────────────────────────────────────────────────────

  /// Search stations matching [query].
  ///
  /// Returns at most 8 results from the `sncf` coverage.
  /// Returns an empty list on any network / parsing error.
  Future<List<NavitiaStation>> searchStations(String query) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/coverage/sncf/places',
        queryParameters: {
          'q': query,
          'type[]': 'stop_area',
          'count': 8,
        },
      );

      final data = response.data;
      if (data == null) return [];

      final places = data['places'] as List<dynamic>?;
      if (places == null) return [];

      final stations = <NavitiaStation>[];
      for (final place in places) {
        final map = place as Map<String, dynamic>?;
        if (map == null) continue;

        final stopArea = map['stop_area'] as Map<String, dynamic>?;
        if (stopArea == null) continue;

        final id = stopArea['id'] as String?;
        final name = stopArea['name'] as String?;
        if (id == null || name == null) continue;

        String? cityName;
        final regions =
            stopArea['administrative_regions'] as List<dynamic>?;
        if (regions != null && regions.isNotEmpty) {
          final first = regions.first as Map<String, dynamic>?;
          cityName = first?['name'] as String?;
        }

        stations.add(NavitiaStation(id: id, name: name, cityName: cityName));
      }
      return stations;
    } catch (_) {
      return [];
    }
  }

  // ── Journey search ──────────────────────────────────────────────────────────

  /// Search journeys between two stop_area IDs.
  ///
  /// [date] is formatted as `YYYYMMDDTHHmmss` for the Navitia API.
  /// Returns an empty list on any network / parsing error.
  Future<List<NavitiaJourney>> searchJourneys({
    required String fromId,
    required String toId,
    required DateTime date,
    int count = 6,
  }) async {
    try {
      final datetime = _formatDatetime(date);

      final response = await _dio.get<Map<String, dynamic>>(
        '/coverage/sncf/journeys',
        queryParameters: {
          'from': fromId,
          'to': toId,
          'datetime': datetime,
          'count': count,
          'min_nb_journeys': 5,
          'data_freshness': 'realtime',
        },
      );

      final data = response.data;
      if (data == null) return [];

      final journeys = data['journeys'] as List<dynamic>?;
      if (journeys == null) return [];

      final results = <NavitiaJourney>[];
      for (final journey in journeys) {
        final j = journey as Map<String, dynamic>?;
        if (j == null) continue;

        final parsed = _parseJourney(j);
        if (parsed != null) results.add(parsed);
      }
      return results;
    } catch (_) {
      return [];
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  /// Formats a [DateTime] to the Navitia format `YYYYMMDDTHHmmss`.
  String _formatDatetime(DateTime dt) {
    final year = dt.year.toString().padLeft(4, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    final second = dt.second.toString().padLeft(2, '0');
    return '$year$month${day}T$hour$minute$second';
  }

  /// Parses a single journey map.
  ///
  /// Only considers sections of type `public_transport`.
  /// Returns null if the journey has no usable public transport section.
  NavitiaJourney? _parseJourney(Map<String, dynamic> j) {
    final departureRaw = j['departure_date_time'] as String?;
    final arrivalRaw = j['arrival_date_time'] as String?;
    final durationSec = j['duration'] as int?;

    if (departureRaw == null || arrivalRaw == null) return null;

    final departureTime = _parseNavitiaDatetime(departureRaw);
    final arrivalTime = _parseNavitiaDatetime(arrivalRaw);
    if (departureTime == null || arrivalTime == null) return null;

    final duration = durationSec != null
        ? Duration(seconds: durationSec)
        : arrivalTime.difference(departureTime);

    // Find the first public_transport section
    final sections = j['sections'] as List<dynamic>?;
    if (sections == null) return null;

    for (final section in sections) {
      final s = section as Map<String, dynamic>?;
      if (s == null) continue;
      if (s['type'] != 'public_transport') continue;

      final display =
          s['display_informations'] as Map<String, dynamic>?;
      if (display == null) continue;

      final trainNumber =
          (display['headsign'] as String?) ?? 'N/A';
      final commercialMode =
          (display['commercial_mode'] as String?) ??
              (display['name'] as String?) ??
              'Train';

      final fromMap = s['from'] as Map<String, dynamic>?;
      final toMap = s['to'] as Map<String, dynamic>?;
      final fromName = (fromMap?['name'] as String?) ?? '';
      final toName = (toMap?['name'] as String?) ?? '';

      // Prefer section-level times when available
      final secDep = s['departure_date_time'] as String?;
      final secArr = s['arrival_date_time'] as String?;
      final sectionDep =
          secDep != null ? _parseNavitiaDatetime(secDep) : null;
      final sectionArr =
          secArr != null ? _parseNavitiaDatetime(secArr) : null;

      // Derive stop_area IDs from the section's from/to objects
      final fromStopArea =
          (fromMap?['stop_area'] as Map<String, dynamic>?) ??
              (fromMap?['stop_point'] as Map<String, dynamic>?);
      final toStopArea =
          (toMap?['stop_area'] as Map<String, dynamic>?) ??
              (toMap?['stop_point'] as Map<String, dynamic>?);
      final fromId =
          (fromStopArea?['id'] as String?) ?? '';
      final toId =
          (toStopArea?['id'] as String?) ?? '';

      return NavitiaJourney(
        departureTime: sectionDep ?? departureTime,
        arrivalTime: sectionArr ?? arrivalTime,
        duration: duration,
        trainNumber: trainNumber,
        commercialMode: commercialMode,
        fromName: fromName,
        toName: toName,
        fromId: fromId,
        toId: toId,
      );
    }

    return null;
  }

  /// Parses a Navitia datetime string `YYYYMMDDTHHmmss` to a [DateTime].
  DateTime? _parseNavitiaDatetime(String raw) {
    // Expected format: 20260318T071500
    if (raw.length < 15) return null;
    try {
      final year = int.parse(raw.substring(0, 4));
      final month = int.parse(raw.substring(4, 6));
      final day = int.parse(raw.substring(6, 8));
      // raw[8] == 'T'
      final hour = int.parse(raw.substring(9, 11));
      final minute = int.parse(raw.substring(11, 13));
      final second = int.parse(raw.substring(13, 15));
      return DateTime(year, month, day, hour, minute, second);
    } catch (_) {
      return null;
    }
  }
}

// ── Model classes ─────────────────────────────────────────────────────────────

class NavitiaStation {
  const NavitiaStation({
    required this.id,
    required this.name,
    this.cityName,
  });

  /// stop_area ID, e.g. `stop_area:SNCF:87391003`
  final String id;

  /// Station name, e.g. `Paris Montparnasse`
  final String name;

  /// City name from administrative_regions, if available
  final String? cityName;
}

class NavitiaJourney {
  const NavitiaJourney({
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.trainNumber,
    required this.commercialMode,
    required this.fromName,
    required this.toName,
    required this.fromId,
    required this.toId,
  });

  final DateTime departureTime;
  final DateTime arrivalTime;
  final Duration duration;

  /// From `display_informations.headsign`, e.g. `8543`
  final String trainNumber;

  /// Commercial mode, e.g. `TGV`, `Intercités`
  final String commercialMode;

  final String fromName;
  final String toName;
  final String fromId;
  final String toId;
}

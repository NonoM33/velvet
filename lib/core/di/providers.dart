export 'package:velvet/core/router/app_router.dart' show routerProvider;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Shared Preferences ────────────────────────────────────────────────────────

final sharedPreferencesProvider =
    AsyncNotifierProvider<_SharedPreferencesNotifier, SharedPreferences>(
  _SharedPreferencesNotifier.new,
);

class _SharedPreferencesNotifier extends AsyncNotifier<SharedPreferences> {
  @override
  Future<SharedPreferences> build() async {
    return SharedPreferences.getInstance();
  }
}

// ── Dio (HTTP client) ─────────────────────────────────────────────────────────

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.velvet.fr/v1',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'X-App-Version': '1.0.0',
      },
    ),
  );

  // Logger — only in debug mode
  assert(() {
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: false,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ),
    );
    return true;
  }());

  return dio;
});

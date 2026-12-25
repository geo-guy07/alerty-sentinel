import 'dart:convert';

import 'package:http/http.dart' as http;

import '../generated/protocol.dart';
import 'usgs_service.dart';

/// Fetches current temperature and apparent temperature from Open-Meteo (no API key).
class OpenMeteoService {
  OpenMeteoService({this.client});

  final http.Client? client;

  /// Builds the Open-Meteo forecast URI for ([lat], [lng]).
  static Uri buildUri(double lat, double lng) {
    return Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toStringAsFixed(4),
      'longitude': lng.toStringAsFixed(4),
      'current': 'temperature_2m,apparent_temperature',
    });
  }

  /// Fetches the current weather snapshot for ([lat], [lng]).
  Future<WeatherSnapshot> fetchCurrentWeather(double lat, double lng) async {
    final ownsClient = client == null;
    final activeClient = client ?? http.Client();
    try {
      final response = await activeClient
          .get(
            buildUri(lat, lng),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw HttpExceptionWithStatus(
          response.statusCode,
          'Open-Meteo returned HTTP ${response.statusCode}',
        );
      }

      return parseResponse(response.body);
    } finally {
      if (ownsClient) {
        activeClient.close();
      }
    }
  }

  /// Parses an Open-Meteo `/v1/forecast` JSON response into a [WeatherSnapshot].
  static WeatherSnapshot parseResponse(String jsonBody) {
    final decoded = jsonDecode(jsonBody);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected JSON object from Open-Meteo.');
    }

    final current = decoded['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Expected "current" object from Open-Meteo.');
    }

    final tempRaw = current['temperature_2m'];
    final apparentRaw = current['apparent_temperature'];
    if (tempRaw is! num || !tempRaw.isFinite) {
      throw const FormatException('Missing numeric "temperature_2m".');
    }

    final temperatureC = tempRaw.toDouble();
    final apparentTemperatureC = (apparentRaw is num && apparentRaw.isFinite)
        ? apparentRaw.toDouble()
        : temperatureC;

    return WeatherSnapshot(
      temperatureC: temperatureC,
      apparentTemperatureC: apparentTemperatureC,
      fetchedAt: DateTime.now().toUtc(),
    );
  }
}

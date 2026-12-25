import 'package:hello_serverpod_server/src/generated/protocol.dart';
import 'package:hello_serverpod_server/src/hazards/open_meteo_service.dart';
import 'package:hello_serverpod_server/src/hazards/risk_calculator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('OpenMeteoService', () {
    test('parses temperature_2m and apparent_temperature', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.open-meteo.com');
        return http.Response(
          '{"current":{"temperature_2m":39.2,"apparent_temperature":43.6}}',
          200,
        );
      });

      final service = OpenMeteoService(client: client);
      final snapshot = await service.fetchCurrentWeather(26.2183, 78.1828);
      expect(snapshot.temperatureC, 39.2);
      expect(snapshot.apparentTemperatureC, 43.6);
    });
  });

  group('RiskCalculator', () {
    test('scores heat thresholds accurately', () {
      expect(RiskCalculator.scoreHeat(25.0), 0);
      expect(RiskCalculator.scoreHeat(35.0), inInclusiveRange(30, 35));
      expect(RiskCalculator.scoreHeat(40.0), inInclusiveRange(55, 60));
      expect(RiskCalculator.scoreHeat(45.0), inInclusiveRange(80, 100));
    });

    test('computes Low risk when calm and no nearby quakes', () {
      final now = DateTime.utc(2026, 12, 25, 12, 0);
      final result = RiskCalculator.calculate(
        lat: 26.2183,
        lng: 78.1828,
        events: const [],
        weather: WeatherSnapshot(
          temperatureC: 24.0,
          apparentTemperatureC: 24.0,
          fetchedAt: now,
        ),
        now: now,
      );

      expect(result.score, 0);
      expect(result.level, 'Low');
      expect(result.advice, contains('Keep live alerts active'));
    });

    test('computes High/Severe risk for strong nearby earthquake + heat', () {
      final now = DateTime.utc(2026, 12, 25, 12, 0);
      final events = [
        HazardEvent(
          externalId: 'eq-strong',
          hazardType: 'earthquake',
          title: 'M 5.8 - Nearby',
          place: 'Nearby Fault',
          magnitude: 5.8,
          latitude: 26.25,
          longitude: 78.20,
          occurredAt: now.subtract(const Duration(hours: 1)),
          source: 'usgs',
          createdAt: now,
        ),
      ];

      final result = RiskCalculator.calculate(
        lat: 26.2183,
        lng: 78.1828,
        events: events,
        weather: WeatherSnapshot(
          temperatureC: 41.0,
          apparentTemperatureC: 44.0,
          fetchedAt: now,
        ),
        now: now,
      );

      expect(result.earthquakeScore, greaterThanOrEqualTo(50));
      expect(result.heatScore, greaterThanOrEqualTo(55));
      expect(result.score, greaterThanOrEqualTo(75));
      expect(result.level, 'Severe');
      expect(result.advice, contains('aftershocks'));
      expect(result.advice, contains('12:00-16:00'));
    });
  });
}

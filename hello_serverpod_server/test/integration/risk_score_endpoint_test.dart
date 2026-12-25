import 'package:hello_serverpod_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given HazardEndpoint.getRiskScore', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();

    test(
      'when recent nearby earthquake exists then returns elevated score and caches result',
      () async {
        final now = DateTime.now().toUtc();
        await HazardEvent.db.insertRow(
          session,
          HazardEvent(
            externalId: 'risk-test-eq-1',
            hazardType: 'earthquake',
            title: 'M 5.7 - Risk Test',
            place: 'Risk Test Epicenter',
            magnitude: 5.7,
            latitude: 26.22,
            longitude: 78.19,
            occurredAt: now.subtract(const Duration(minutes: 30)),
            source: 'usgs',
            createdAt: now,
          ),
        );

        // Pre-seed weather cache so integration test stays deterministic offline.
        await session.caches.local.put(
          'weather:26.22:78.18',
          WeatherSnapshot(
            temperatureC: 36.0,
            apparentTemperatureC: 38.0,
            fetchedAt: now,
          ),
          lifetime: const Duration(minutes: 10),
        );

        final result = await endpoints.hazard.getRiskScore(
          sessionBuilder,
          26.2183,
          78.1828,
        );

        expect(result.nearbyEventCount, 1);
        expect(result.maxMagnitude, 5.7);
        expect(result.earthquakeScore, greaterThanOrEqualTo(50));
        expect(result.heatScore, inInclusiveRange(30, 55));
        expect(result.score, greaterThanOrEqualTo(55));
        expect(result.level, anyOf('High', 'Severe'));

        // Second call hits risk cache.
        final cached = await endpoints.hazard.getRiskScore(
          sessionBuilder,
          26.2183,
          78.1828,
        );
        expect(cached.score, result.score);
        expect(cached.computedAt, result.computedAt);
      },
    );
  });
}

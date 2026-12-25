import 'dart:convert';

import 'package:hello_serverpod_server/src/hazards/usgs_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('UsgsService.parseGeoJson', () {
    test('parses valid USGS earthquake features with GeoJSON coordinates', () {
      const sampleJson = '''
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature",
      "id": "us7000abc1",
      "properties": {
        "mag": 5.4,
        "place": "12 km NNE of Gwalior, India",
        "time": 1766640000000,
        "url": "https://earthquake.usgs.gov/earthquakes/eventpage/us7000abc1",
        "title": "M 5.4 - 12 km NNE of Gwalior, India"
      },
      "geometry": {
        "type": "Point",
        "coordinates": [78.1828, 26.2183, 14.5]
      }
    },
    {
      "type": "Feature",
      "id": "us7000abc2",
      "properties": {
        "mag": 3,
        "place": "",
        "time": 1766643600000
      },
      "geometry": {
        "type": "Point",
        "coordinates": [-122.4194, 37.7749]
      }
    }
  ]
}
''';

      final events = UsgsService.parseGeoJson(sampleJson);
      expect(events, hasLength(2));

      final first = events[0];
      expect(first.externalId, 'us7000abc1');
      expect(first.hazardType, 'earthquake');
      expect(first.magnitude, 5.4);
      expect(first.place, '12 km NNE of Gwalior, India');
      expect(first.title, 'M 5.4 - 12 km NNE of Gwalior, India');
      expect(first.latitude, 26.2183);
      expect(first.longitude, 78.1828);
      expect(first.depthKm, 14.5);
      expect(
        first.occurredAt,
        DateTime.fromMillisecondsSinceEpoch(1766640000000, isUtc: true),
      );
      expect(first.source, 'usgs');
      expect(
        first.url,
        'https://earthquake.usgs.gov/earthquakes/eventpage/us7000abc1',
      );

      final second = events[1];
      expect(second.externalId, 'us7000abc2');
      expect(second.magnitude, 3.0);
      expect(second.place, 'Unknown location');
      expect(second.title, 'M 3.0 - Unknown location');
      expect(second.depthKm, isNull);
    });

    test(
      'skips features with null magnitude, invalid coords, or duplicates',
      () {
        const sampleJson = '''
{
  "type": "FeatureCollection",
  "features": [
    {
      "id": "null-mag",
      "properties": {"mag": null, "place": "Nowhere", "time": 1766640000000},
      "geometry": {"type": "Point", "coordinates": [10.0, 20.0, 5.0]}
    },
    {
      "id": "bad-lat",
      "properties": {"mag": 4.0, "place": "Pole", "time": 1766640000000},
      "geometry": {"type": "Point", "coordinates": [10.0, 95.0, 5.0]}
    },
    {
      "id": "dup-1",
      "properties": {"mag": 4.2, "place": "First", "time": 1766640000000},
      "geometry": {"type": "Point", "coordinates": [77.2, 28.6, 10.0]}
    },
    {
      "id": "dup-1",
      "properties": {"mag": 4.9, "place": "Second", "time": 1766640000000},
      "geometry": {"type": "Point", "coordinates": [77.2, 28.6, 10.0]}
    }
  ]
}
''';

        final events = UsgsService.parseGeoJson(sampleJson);
        expect(events, hasLength(1));
        expect(events.single.externalId, 'dup-1');
        expect(events.single.place, 'First');
      },
    );

    test('throws FormatException on invalid GeoJSON shape', () {
      expect(
        () => UsgsService.parseGeoJson('{"type": "FeatureCollection"}'),
        throwsFormatException,
      );
    });

    test(
      'fetchEarthquakes uses HTTP client and throws on non-200 status',
      () async {
        final okClient = MockClient((request) async {
          return http.Response(
            jsonEncode({
              'type': 'FeatureCollection',
              'features': [
                {
                  'id': 'mock-eq-1',
                  'properties': {
                    'mag': 4.8,
                    'place': 'Test Ridge',
                    'time': 1766640000000,
                  },
                  'geometry': {
                    'type': 'Point',
                    'coordinates': [75.0, 25.0, 8.0],
                  },
                },
              ],
            }),
            200,
          );
        });

        final service = UsgsService(client: okClient);
        final events = await service.fetchEarthquakes();
        expect(events, hasLength(1));
        expect(events.single.externalId, 'mock-eq-1');

        final failClient = MockClient(
          (_) async => http.Response('Service Unavailable', 503),
        );
        final failingService = UsgsService(client: failClient);
        await expectLater(
          failingService.fetchEarthquakes(),
          throwsA(isA<HttpExceptionWithStatus>()),
        );
      },
    );
  });
}

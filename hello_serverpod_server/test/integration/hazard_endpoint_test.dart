import 'package:hello_serverpod_server/src/hazards/hazard_ingest_service.dart';
import 'package:hello_serverpod_server/src/hazards/usgs_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given HazardEndpoint and HazardIngestService', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();

    test(
      'when ingesting twice then skips duplicates and filters nearby events',
      () async {
        final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
        final mockClient = MockClient((_) async {
          return http.Response(
            '''
{
  "type": "FeatureCollection",
  "features": [
    {
      "id": "near-gwalior",
      "properties": {"mag": 4.7, "place": "Near Gwalior", "time": $nowMs},
      "geometry": {"type": "Point", "coordinates": [78.20, 26.25, 10.0]}
    },
    {
      "id": "far-tokyo",
      "properties": {"mag": 6.1, "place": "Off Honshu", "time": $nowMs},
      "geometry": {"type": "Point", "coordinates": [140.0, 36.0, 30.0]}
    }
  ]
}
''',
            200,
          );
        });

        final ingestService = HazardIngestService(
          usgsService: UsgsService(client: mockClient),
        );

        final first = await ingestService.ingestFromUsgs(session);
        expect(first.fetchedCount, 2);
        expect(first.insertedCount, 2);
        expect(first.skippedCount, 0);

        final second = await ingestService.ingestFromUsgs(session);
        expect(second.fetchedCount, 2);
        expect(second.insertedCount, 0);
        expect(second.skippedCount, 2);

        final nearby = await endpoints.hazard.getNearbyEvents(
          sessionBuilder,
          26.2183,
          78.1828,
          150,
          24,
        );
        expect(nearby, hasLength(1));
        expect(nearby.single.externalId, 'near-gwalior');

        // Calling again hits the local cache and returns the same list.
        final cached = await endpoints.hazard.getNearbyEvents(
          sessionBuilder,
          26.2183,
          78.1828,
          150,
          24,
        );
        expect(cached, hasLength(1));
        expect(cached.single.externalId, 'near-gwalior');
      },
    );
  });
}

import 'package:hello_serverpod_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given HazardEvent table', (sessionBuilder, _) {
    final session = sessionBuilder.build();

    test('when inserting events then enforces unique externalId', () async {
      final now = DateTime.now().toUtc();
      final inserted = await HazardEvent.db.insertRow(
        session,
        HazardEvent(
          externalId: 'usgs-test-1',
          hazardType: 'earthquake',
          title: 'M 4.5 - Near Gwalior',
          place: 'Near Gwalior',
          magnitude: 4.5,
          latitude: 26.2183,
          longitude: 78.1828,
          depthKm: 10.0,
          occurredAt: now,
          source: 'usgs',
          createdAt: now,
        ),
      );
      expect(inserted.id, isNotNull);

      await expectLater(
        HazardEvent.db.insertRow(
          session,
          HazardEvent(
            externalId: 'usgs-test-1',
            hazardType: 'earthquake',
            title: 'Duplicate event',
            place: 'Near Gwalior',
            magnitude: 4.5,
            latitude: 26.2183,
            longitude: 78.1828,
            occurredAt: now,
            source: 'usgs',
            createdAt: now,
          ),
        ),
        throwsException,
      );
    });
  });
}

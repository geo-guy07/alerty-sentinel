import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../alerts/alert_pipeline_service.dart';
import '../generated/protocol.dart';
import '../hazards/geo_math.dart';
import '../hazards/hazard_ingest_service.dart';

/// Admin-only endpoint for simulating hazard events during demos and testing.
class AdminEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  @override
  Set<Scope> get requiredScopes => {Scope.admin};

  /// Inserts a simulated earthquake [HazardEvent], invalidates nearby caches,
  /// and runs the live [AlertPipelineService] to notify matching subscribers.
  Future<HazardEvent> simulateEarthquake(
    Session session,
    double lat,
    double lng,
    double magnitude, {
    String? place,
  }) async {
    validateCoordinates(lat, lng);
    if (!magnitude.isFinite || magnitude <= 0 || magnitude > 10) {
      throw ArgumentError.value(
        magnitude,
        'magnitude',
        'Magnitude must be between 0 (exclusive) and 10.',
      );
    }

    final cleanPlace = (place != null && place.trim().isNotEmpty)
        ? place.trim()
        : 'Simulated Epicenter (${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)})';
    final now = DateTime.now().toUtc();
    final externalId = 'sim-${const Uuid().v4()}';

    final inserted = await HazardEvent.db.insertRow(
      session,
      HazardEvent(
        externalId: externalId,
        hazardType: 'earthquake',
        title: 'M ${magnitude.toStringAsFixed(1)} - $cleanPlace [SIMULATED]',
        place: cleanPlace,
        magnitude: magnitude,
        latitude: lat,
        longitude: lng,
        depthKm: 10.0,
        occurredAt: now,
        source: 'simulation',
        createdAt: now,
      ),
    );

    await session.caches.local.invalidateGroup(
      HazardIngestService.nearbyCacheGroup,
    );

    final alerts = await AlertPipelineService().dispatchForEvents(
      session,
      [inserted],
    );

    final msg =
        'Admin simulated earthquake $externalId (M ${magnitude.toStringAsFixed(1)} at '
        '$lat,$lng) -> ${alerts.length} alerts dispatched';
    session.log(msg);
    stdout.writeln('[Alerty] $msg');

    return inserted;
  }
}

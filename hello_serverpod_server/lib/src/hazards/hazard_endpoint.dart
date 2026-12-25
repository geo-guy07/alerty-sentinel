import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'geo_math.dart';
import 'hazard_ingest_service.dart';

/// Public endpoint for querying nearby hazard events and risk scores.
class HazardEndpoint extends Endpoint {
  static const _cacheLifetime = Duration(minutes: 5);

  /// Returns recent hazard events within [radiusKm] of ([lat], [lng])
  /// from the last [hours] hours, sorted newest first.
  ///
  /// Results are cached briefly in [Session.caches.local] keyed by rounded
  /// coordinates, radius, and lookback window.
  Future<List<HazardEvent>> getNearbyEvents(
    Session session,
    double lat,
    double lng,
    double radiusKm,
    int hours,
  ) async {
    validateCoordinates(lat, lng);
    if (!radiusKm.isFinite || radiusKm <= 0 || radiusKm > 20000) {
      throw ArgumentError.value(
        radiusKm,
        'radiusKm',
        'Radius must be between 0 (exclusive) and 20000 km.',
      );
    }
    if (hours <= 0 || hours > 168) {
      throw ArgumentError.value(
        hours,
        'hours',
        'Lookback hours must be between 1 and 168.',
      );
    }

    final cacheKey =
        'nearby:${roundCoordKey(lat)}:${roundCoordKey(lng)}:'
        '${radiusKm.round()}:$hours';

    final cached = await session.caches.local.get<NearbyHazardsCache>(
      cacheKey,
      CacheMissHandler(
        () async {
          final cutoff = DateTime.now().toUtc().subtract(
            Duration(hours: hours),
          );
          final candidates = await HazardEvent.db.find(
            session,
            where: (t) => t.occurredAt >= cutoff,
            orderBy: (t) => t.occurredAt.desc(),
          );

          final nearby = candidates
              .where(
                (event) =>
                    haversineKm(lat, lng, event.latitude, event.longitude) <=
                    radiusKm,
              )
              .toList();

          return NearbyHazardsCache(events: nearby);
        },
        lifetime: _cacheLifetime,
        group: HazardIngestService.nearbyCacheGroup,
      ),
    );

    return cached?.events ?? const <HazardEvent>[];
  }
}

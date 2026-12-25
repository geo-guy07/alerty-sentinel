import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'geo_math.dart';
import 'hazard_ingest_service.dart';
import 'open_meteo_service.dart';
import 'risk_calculator.dart';

/// Public endpoint for querying nearby hazard events and risk scores.
class HazardEndpoint extends Endpoint {
  static const _cacheLifetime = Duration(minutes: 5);
  static const _weatherAndRiskCacheLifetime = Duration(minutes: 10);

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
          var candidates = await HazardEvent.db.find(
            session,
            where: (t) => t.occurredAt >= cutoff,
            orderBy: (t) => t.occurredAt.desc(),
          );

          // Cold-start safety net (e.g. Starter plan wake-up before first tick).
          if (candidates.isEmpty &&
              session.serverpod.runMode != ServerpodRunMode.test) {
            try {
              await HazardIngestService().ingestFromUsgs(session);
              candidates = await HazardEvent.db.find(
                session,
                where: (t) => t.occurredAt >= cutoff,
                orderBy: (t) => t.occurredAt.desc(),
              );
            } catch (e, stackTrace) {
              session.log(
                'On-demand USGS seed failed during getNearbyEvents.',
                level: LogLevel.warning,
                exception: e,
                stackTrace: stackTrace,
              );
            }
          }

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

  /// Computes a 0-100 hyperlocal [RiskResult] combining recent nearby
  /// earthquakes and cached Open-Meteo heat conditions.
  Future<RiskResult> getRiskScore(
    Session session,
    double lat,
    double lng,
  ) async {
    validateCoordinates(lat, lng);

    final coordKey = '${roundCoordKey(lat)}:${roundCoordKey(lng)}';
    final riskCacheKey = 'risk:$coordKey';

    final cachedRisk = await session.caches.local.get<RiskResult>(
      riskCacheKey,
      CacheMissHandler(
        () async {
          final events = await getNearbyEvents(
            session,
            lat,
            lng,
            RiskCalculator.defaultRadiusKm,
            RiskCalculator.defaultLookbackHours,
          );

          final weather = await _getCachedWeather(session, lat, lng, coordKey);
          return RiskCalculator.calculate(
            lat: lat,
            lng: lng,
            events: events,
            weather: weather,
          );
        },
        lifetime: _weatherAndRiskCacheLifetime,
        group: HazardIngestService.nearbyCacheGroup,
      ),
    );

    return cachedRisk ??
        RiskCalculator.calculate(lat: lat, lng: lng, events: const []);
  }

  Future<WeatherSnapshot?> _getCachedWeather(
    Session session,
    double lat,
    double lng,
    String coordKey,
  ) async {
    final weatherKey = 'weather:$coordKey';
    try {
      return await session.caches.local.get<WeatherSnapshot>(
        weatherKey,
        CacheMissHandler(
          () async => OpenMeteoService().fetchCurrentWeather(lat, lng),
          lifetime: _weatherAndRiskCacheLifetime,
        ),
      );
    } catch (e, stackTrace) {
      session.log(
        'Open-Meteo weather fetch failed for $coordKey; scoring earthquakes only.',
        level: LogLevel.warning,
        exception: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}

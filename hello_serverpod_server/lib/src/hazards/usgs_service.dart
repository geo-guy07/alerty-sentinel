import 'dart:convert';

import 'package:http/http.dart' as http;

import '../generated/protocol.dart';

/// Fetches and parses earthquake hazard events from the USGS GeoJSON feed.
class UsgsService {
  UsgsService({this.client, Uri? feedUri})
    : _feedUri = feedUri ?? defaultFeedUri;

  /// USGS all-earthquakes feed for the past 24 hours.
  static final Uri defaultFeedUri = Uri.parse(
    'https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_day.geojson',
  );

  /// USGS M2.5+ earthquakes feed for the past 24 hours.
  static final Uri significantDayFeedUri = Uri.parse(
    'https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/2.5_day.geojson',
  );

  final http.Client? client;
  final Uri _feedUri;

  /// Downloads the USGS GeoJSON feed and returns parsed [HazardEvent] rows.
  Future<List<HazardEvent>> fetchEarthquakes() async {
    final ownsClient = client == null;
    final activeClient = client ?? http.Client();
    try {
      final response = await activeClient
          .get(
            _feedUri,
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw HttpExceptionWithStatus(
          response.statusCode,
          'USGS feed returned HTTP ${response.statusCode}',
        );
      }
      return parseGeoJson(response.body);
    } finally {
      if (ownsClient) {
        activeClient.close();
      }
    }
  }

  /// Parses a USGS GeoJSON FeatureCollection string into [HazardEvent] objects.
  static List<HazardEvent> parseGeoJson(String jsonBody) {
    final decoded = jsonDecode(jsonBody);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a GeoJSON object at root.');
    }

    final features = decoded['features'];
    if (features is! List) {
      throw const FormatException('Expected a "features" array in GeoJSON.');
    }

    final seenIds = <String>{};
    final events = <HazardEvent>[];
    final now = DateTime.now().toUtc();

    for (final rawFeature in features) {
      final event = _parseFeature(rawFeature, now);
      if (event == null) continue;
      if (seenIds.add(event.externalId)) {
        events.add(event);
      }
    }
    return events;
  }

  static HazardEvent? _parseFeature(dynamic rawFeature, DateTime now) {
    if (rawFeature is! Map<String, dynamic>) return null;

    final externalId = rawFeature['id']?.toString().trim();
    if (externalId == null || externalId.isEmpty) return null;

    final props = rawFeature['properties'];
    final geometry = rawFeature['geometry'];
    if (props is! Map<String, dynamic> || geometry is! Map<String, dynamic>) {
      return null;
    }

    final magRaw = props['mag'];
    if (magRaw is! num || !magRaw.isFinite) {
      // USGS occasionally emits null magnitudes before final review; skip them.
      return null;
    }
    final magnitude = magRaw.toDouble();

    final coords = geometry['coordinates'];
    if (coords is! List || coords.length < 2) return null;
    final lngRaw = coords[0];
    final latRaw = coords[1];
    if (lngRaw is! num || latRaw is! num) return null;

    final longitude = lngRaw.toDouble();
    final latitude = latRaw.toDouble();
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }

    final depthRaw = coords.length >= 3 ? coords[2] : null;
    final depthKm = depthRaw is num && depthRaw.isFinite
        ? depthRaw.toDouble()
        : null;

    final timeMs = props['time'];
    final occurredAt = timeMs is int
        ? DateTime.fromMillisecondsSinceEpoch(timeMs, isUtc: true)
        : now;

    final place = (props['place'] as String?)?.trim();
    final safePlace = (place != null && place.isNotEmpty)
        ? place
        : 'Unknown location';

    final title = (props['title'] as String?)?.trim();
    final safeTitle = (title != null && title.isNotEmpty)
        ? title
        : 'M ${magnitude.toStringAsFixed(1)} - $safePlace';

    final url = (props['url'] as String?)?.trim();

    return HazardEvent(
      externalId: externalId,
      hazardType: 'earthquake',
      title: safeTitle,
      place: safePlace,
      magnitude: magnitude,
      latitude: latitude,
      longitude: longitude,
      depthKm: depthKm,
      occurredAt: occurredAt,
      source: 'usgs',
      url: (url != null && url.isNotEmpty) ? url : null,
      createdAt: now,
    );
  }
}

/// Exception thrown when an upstream HTTP request returns a non-200 status.
class HttpExceptionWithStatus implements Exception {
  HttpExceptionWithStatus(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'HttpExceptionWithStatus($statusCode): $message';
}

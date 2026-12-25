import 'dart:math';

/// Earth's mean radius in kilometers.
const double _earthRadiusKm = 6371.0;

/// Computes great-circle distance in kilometers between two WGS84 coordinates.
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  final dLat = _degToRad(lat2 - lat1);
  final dLng = _degToRad(lng2 - lng1);
  final a =
      sin(dLat / 2) * sin(dLat / 2) +
      cos(_degToRad(lat1)) *
          cos(_degToRad(lat2)) *
          sin(dLng / 2) *
          sin(dLng / 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return _earthRadiusKm * c;
}

double _degToRad(double degrees) => degrees * (pi / 180.0);

/// Validates latitude and longitude bounds, throwing [ArgumentError] if invalid.
void validateCoordinates(double lat, double lng) {
  if (!lat.isFinite || lat < -90 || lat > 90) {
    throw ArgumentError.value(
      lat,
      'lat',
      'Latitude must be between -90 and 90.',
    );
  }
  if (!lng.isFinite || lng < -180 || lng > 180) {
    throw ArgumentError.value(
      lng,
      'lng',
      'Longitude must be between -180 and 180.',
    );
  }
}

/// Rounds a coordinate to 2 decimal places (~1.1 km) for cache keys.
String roundCoordKey(double value) => value.toStringAsFixed(2);

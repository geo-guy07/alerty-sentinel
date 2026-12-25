import 'dart:math';

import '../generated/protocol.dart';
import 'geo_math.dart';

/// Pure, rule-based hyperlocal hazard risk scoring engine.
class RiskCalculator {
  /// Default earthquake assessment radius in kilometers.
  static const double defaultRadiusKm = 150.0;

  /// Default earthquake lookback window in hours.
  static const int defaultLookbackHours = 48;

  /// Computes a 0-100 [RiskResult] from nearby [events] and optional [weather].
  static RiskResult calculate({
    required double lat,
    required double lng,
    required List<HazardEvent> events,
    WeatherSnapshot? weather,
    double radiusKm = defaultRadiusKm,
    DateTime? now,
  }) {
    final referenceTime = (now ?? DateTime.now()).toUtc();
    var eqContribution = 0.0;
    var nearbyCount = 0;
    double? maxMag;

    for (final event in events) {
      final distanceKm = haversineKm(
        lat,
        lng,
        event.latitude,
        event.longitude,
      );
      if (distanceKm > radiusKm) continue;

      nearbyCount += 1;
      if (maxMag == null || event.magnitude > maxMag) {
        maxMag = event.magnitude;
      }

      final ageHours =
          referenceTime.difference(event.occurredAt.toUtc()).inMinutes / 60.0;
      if (ageHours > defaultLookbackHours) continue;

      final magWeight = pow(2.0, (event.magnitude - 2.0).clamp(0.0, 8.0));
      final distanceFactor = 1.0 / (1.0 + distanceKm / 40.0);
      final recencyFactor =
          1.0 - 0.5 * (ageHours / defaultLookbackHours).clamp(0.0, 1.0);

      eqContribution += magWeight * 6.0 * distanceFactor * recencyFactor;
    }

    final earthquakeScore = eqContribution.round().clamp(0, 100);
    final heatScore = weather == null
        ? 0
        : scoreHeat(weather.apparentTemperatureC);

    final primary = max(earthquakeScore, heatScore);
    final secondary = min(earthquakeScore, heatScore);
    final finalScore = (primary + (secondary * 0.25).round()).clamp(0, 100);
    final level = levelForScore(finalScore);
    final advice = buildAdvice(
      level: level,
      earthquakeScore: earthquakeScore,
      heatScore: heatScore,
      nearbyEventCount: nearbyCount,
      maxMagnitude: maxMag,
      apparentTemperatureC: weather?.apparentTemperatureC,
    );

    return RiskResult(
      score: finalScore,
      level: level,
      advice: advice,
      earthquakeScore: earthquakeScore,
      heatScore: heatScore,
      nearbyEventCount: nearbyCount,
      maxMagnitude: maxMag,
      temperatureC: weather?.temperatureC,
      apparentTemperatureC: weather?.apparentTemperatureC,
      computedAt: referenceTime,
    );
  }

  /// Scores apparent temperature (Celsius) on a 0-100 scale.
  ///
  /// Thresholds: >=35°C Moderate (30+), >=40°C High (55+), >=45°C Severe (80+).
  static int scoreHeat(double apparentTempC) {
    if (apparentTempC <= 28.0) return 0;
    if (apparentTempC < 32.0) {
      return (((apparentTempC - 28.0) / 4.0) * 15.0).round();
    }
    if (apparentTempC < 35.0) {
      return (15.0 + ((apparentTempC - 32.0) / 3.0) * 15.0).round();
    }
    if (apparentTempC < 40.0) {
      return (30.0 + ((apparentTempC - 35.0) / 5.0) * 25.0).round();
    }
    if (apparentTempC < 45.0) {
      return (55.0 + ((apparentTempC - 40.0) / 5.0) * 25.0).round();
    }
    return (80.0 + ((apparentTempC - 45.0) / 5.0) * 20.0).round().clamp(
      80,
      100,
    );
  }

  /// Maps a 0-100 score to Low / Moderate / High / Severe.
  static String levelForScore(int score) {
    if (score >= 75) return 'Severe';
    if (score >= 50) return 'High';
    if (score >= 25) return 'Moderate';
    return 'Low';
  }

  /// Generates plain-language, rule-based safety advice from active hazards.
  static String buildAdvice({
    required String level,
    required int earthquakeScore,
    required int heatScore,
    required int nearbyEventCount,
    double? maxMagnitude,
    double? apparentTemperatureC,
  }) {
    final parts = <String>[];

    if (earthquakeScore >= 50) {
      parts.add(
        'Elevated seismic activity nearby (up to M ${maxMagnitude?.toStringAsFixed(1) ?? "?"}). '
        'Expect potential aftershocks, secure loose items, and be ready to Drop, Cover, and Hold On.',
      );
    } else if (earthquakeScore >= 25) {
      parts.add(
        '$nearbyEventCount recent tremor(s) within 150 km. '
        'Check emergency supplies and keep alerts enabled.',
      );
    }

    if (heatScore >= 80) {
      parts.add(
        'Dangerous extreme heat (feels like ${apparentTemperatureC?.toStringAsFixed(1)}°C). '
        'Stay indoors in cooling, avoid outdoor exertion, and hydrate continuously.',
      );
    } else if (heatScore >= 55) {
      parts.add(
        'High heat stress (feels like ${apparentTemperatureC?.toStringAsFixed(1)}°C). '
        'Avoid outdoor activity between 12:00-16:00 and drink water regularly.',
      );
    } else if (heatScore >= 30) {
      parts.add(
        'Warm conditions (feels like ${apparentTemperatureC?.toStringAsFixed(1)}°C). '
        'Limit prolonged midday sun exposure and stay hydrated.',
      );
    }

    if (parts.isEmpty) {
      return 'Risk is $level nearby. Keep live alerts active to get notified immediately if conditions change.';
    }
    return parts.join(' ');
  }
}

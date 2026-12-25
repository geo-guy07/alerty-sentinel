import 'package:hello_serverpod_server/src/hazards/geo_math.dart';
import 'package:hello_serverpod_server/src/middleware/rate_limit_middleware.dart';
import 'package:test/test.dart';

void main() {
  group('geo_math', () {
    test('haversineKm computes distance accurately', () {
      // Gwalior (26.2183, 78.1828) to Agra (27.1767, 78.0081) is ~108 km.
      final km = haversineKm(26.2183, 78.1828, 27.1767, 78.0081);
      expect(km, inInclusiveRange(105.0, 112.0));
      expect(haversineKm(26.2, 78.1, 26.2, 78.1), 0.0);
    });

    test('validateCoordinates rejects invalid coordinates', () {
      expect(() => validateCoordinates(91, 0), throwsArgumentError);
      expect(() => validateCoordinates(0, -181), throwsArgumentError);
      expect(() => validateCoordinates(double.nan, 0), throwsArgumentError);
      expect(() => validateCoordinates(26.2, 78.1), returnsNormally);
    });
  });

  group('RateLimitMiddleware', () {
    test('allows up to maxRequests in window then blocks until reset', () {
      var now = DateTime.utc(2026, 12, 25, 10, 0, 0);
      final limiter = RateLimitMiddleware(
        maxRequests: 3,
        window: const Duration(seconds: 60),
        clock: () => now,
      );

      expect(limiter.evaluate('1.2.3.4').allowed, isTrue);
      expect(limiter.evaluate('1.2.3.4').allowed, isTrue);
      expect(limiter.evaluate('1.2.3.4').allowed, isTrue);

      final blocked = limiter.evaluate('1.2.3.4');
      expect(blocked.allowed, isFalse);
      expect(blocked.retryAfterSeconds, 60);

      // Different IP is unaffected.
      expect(limiter.evaluate('5.6.7.8').allowed, isTrue);

      // After window elapses, counter resets.
      now = now.add(const Duration(seconds: 61));
      expect(limiter.evaluate('1.2.3.4').allowed, isTrue);
    });
  });
}

import 'dart:collection';
import 'dart:convert';

import 'package:serverpod/serverpod.dart';

/// Fixed-window per-IP rate limiting middleware for public API endpoints.
class RateLimitMiddleware {
  RateLimitMiddleware({
    this.maxRequests = 60,
    this.window = const Duration(minutes: 1),
    this.protectedPathPrefixes = const ['/hazard'],
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Maximum requests allowed per client key inside [window].
  final int maxRequests;

  /// Duration of each counting window.
  final Duration window;

  /// Endpoint URL path prefixes protected by this rate limiter.
  final List<String> protectedPathPrefixes;

  final DateTime Function() _clock;
  final Map<String, _WindowCounter> _counters =
      HashMap<String, _WindowCounter>();

  /// Wraps a Relic [Handler] to enforce per-IP rate limits on protected routes.
  Handler call(Handler next) {
    return (Request request) async {
      final path = request.url.path;
      if (!_isProtectedPath(path)) {
        return next(request);
      }

      final clientKey = _extractClientKey(request);
      final now = _clock();
      final decision = evaluate(clientKey, now: now);

      if (!decision.allowed) {
        return Response(
          429,
          headers: Headers.fromMap({
            'retry-after': ['${decision.retryAfterSeconds}'],
          }),
          body: Body.fromString(
            jsonEncode({
              'error': 'rate_limit_exceeded',
              'message':
                  'Too many requests. Retry after ${decision.retryAfterSeconds}s.',
            }),
            mimeType: MimeType.json,
          ),
        );
      }

      return next(request);
    };
  }

  /// Records a request for [clientKey] at [now] and returns whether it is allowed.
  RateLimitDecision evaluate(String clientKey, {DateTime? now}) {
    final timestamp = now ?? _clock();
    _pruneExpired(timestamp);

    final existing = _counters[clientKey];
    if (existing == null ||
        timestamp.difference(existing.windowStart) >= window) {
      _counters[clientKey] = _WindowCounter(windowStart: timestamp, count: 1);
      return const RateLimitDecision(allowed: true, retryAfterSeconds: 0);
    }

    if (existing.count >= maxRequests) {
      final remaining = window - timestamp.difference(existing.windowStart);
      final retrySeconds = (remaining.inMilliseconds / 1000).ceil().clamp(
        1,
        3600,
      );
      return RateLimitDecision(allowed: false, retryAfterSeconds: retrySeconds);
    }

    existing.count += 1;
    return const RateLimitDecision(allowed: true, retryAfterSeconds: 0);
  }

  bool _isProtectedPath(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    for (final prefix in protectedPathPrefixes) {
      if (normalized == prefix || normalized.startsWith('$prefix/')) {
        return true;
      }
    }
    return false;
  }

  String _extractClientKey(Request request) {
    final forwardedFor = request.headers['x-forwarded-for']?.firstOrNull;
    if (forwardedFor != null && forwardedFor.trim().isNotEmpty) {
      return forwardedFor.split(',').first.trim();
    }
    return request.connectionInfo.remote.address.toString();
  }

  void _pruneExpired(DateTime now) {
    if (_counters.length < 512) return;
    _counters.removeWhere(
      (_, counter) => now.difference(counter.windowStart) >= window,
    );
  }
}

/// Result of a single rate-limit evaluation.
class RateLimitDecision {
  const RateLimitDecision({
    required this.allowed,
    required this.retryAfterSeconds,
  });

  final bool allowed;
  final int retryAfterSeconds;
}

class _WindowCounter {
  _WindowCounter({required this.windowStart, required this.count});

  final DateTime windowStart;
  int count;
}

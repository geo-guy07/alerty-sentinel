import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import '../hazards/geo_math.dart';

/// Authenticated endpoint for managing a user's hazard alert subscription.
class SubscriptionEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Creates or updates the signed-in user's hazard monitoring subscription.
  Future<Subscription> subscribe(
    Session session,
    double lat,
    double lng,
    double radiusKm,
    double minMagnitude,
  ) async {
    validateCoordinates(lat, lng);
    if (!radiusKm.isFinite || radiusKm < 1 || radiusKm > 20000) {
      throw ArgumentError.value(
        radiusKm,
        'radiusKm',
        'Radius must be between 1 and 20000 km.',
      );
    }
    if (!minMagnitude.isFinite || minMagnitude < 0 || minMagnitude > 10) {
      throw ArgumentError.value(
        minMagnitude,
        'minMagnitude',
        'Minimum magnitude must be between 0 and 10.',
      );
    }

    final authUserId = session.authenticated!.authUserId;
    final now = DateTime.now().toUtc();
    final existing = await Subscription.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );

    if (existing != null) {
      return Subscription.db.updateRow(
        session,
        existing.copyWith(
          latitude: lat,
          longitude: lng,
          radiusKm: radiusKm,
          minMagnitude: minMagnitude,
          isActive: true,
          updatedAt: now,
        ),
      );
    }

    return Subscription.db.insertRow(
      session,
      Subscription(
        authUserId: authUserId,
        latitude: lat,
        longitude: lng,
        radiusKm: radiusKm,
        minMagnitude: minMagnitude,
        isActive: true,
        updatedAt: now,
      ),
    );
  }

  /// Deactivates the signed-in user's hazard monitoring subscription.
  Future<bool> unsubscribe(Session session) async {
    final authUserId = session.authenticated!.authUserId;
    final existing = await Subscription.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );
    if (existing == null || !existing.isActive) {
      return false;
    }

    await Subscription.db.updateRow(
      session,
      existing.copyWith(
        isActive: false,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    return true;
  }

  /// Returns the signed-in user's active subscription, or `null` if none.
  Future<Subscription?> mySubscription(Session session) async {
    final authUserId = session.authenticated!.authUserId;
    final existing = await Subscription.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );
    if (existing == null || !existing.isActive) {
      return null;
    }
    return existing;
  }
}

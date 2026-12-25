import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../hazards/geo_math.dart';

/// Matches newly ingested or simulated [HazardEvent]s against active
/// [Subscription]s, persists [Alert] rows, and broadcasts them over Serverpod
/// [Session.messages] to connected streaming clients.
class AlertPipelineService {
  /// Returns the per-user MessageCentral channel for live [Alert] delivery.
  static String channelForUser(UuidValue authUserId) => 'alerts:$authUserId';

  /// Evaluates [events] against active subscriptions, creates [Alert] rows,
  /// and pushes each alert to its subscriber's live stream.
  Future<List<Alert>> dispatchForEvents(
    Session session,
    List<HazardEvent> events,
  ) async {
    if (events.isEmpty) return const <Alert>[];

    final subscriptions = await Subscription.db.find(
      session,
      where: (t) => t.isActive.equals(true),
    );
    if (subscriptions.isEmpty) {
      final msg =
          'Alert pipeline complete: events=${events.length}, activeSubs=0, alertsCreated=0';
      session.log(msg);
      stdout.writeln('[Alerty] $msg');
      return const <Alert>[];
    }

    final now = DateTime.now().toUtc();
    final createdAlerts = <Alert>[];

    for (final event in events) {
      final eventId = event.id;
      if (eventId == null) continue;

      for (final sub in subscriptions) {
        final subId = sub.id;
        if (subId == null) continue;
        if (event.magnitude < sub.minMagnitude) continue;

        final distanceKm = haversineKm(
          sub.latitude,
          sub.longitude,
          event.latitude,
          event.longitude,
        );
        if (distanceKm > sub.radiusKm) continue;

        final alreadyExists = await Alert.db.findFirstRow(
          session,
          where: (t) =>
              t.hazardEventId.equals(eventId) & t.subscriptionId.equals(subId),
        );
        if (alreadyExists != null) continue;

        final inserted = await Alert.db.insertRow(
          session,
          Alert(
            hazardEventId: eventId,
            subscriptionId: subId,
            authUserId: sub.authUserId,
            title:
                'M ${event.magnitude.toStringAsFixed(1)} Earthquake (${distanceKm.toStringAsFixed(0)} km away)',
            message:
                '${event.place} — Magnitude ${event.magnitude.toStringAsFixed(1)}, '
                '${distanceKm.toStringAsFixed(1)} km from your monitored location.',
            distanceKm: distanceKm,
            magnitude: event.magnitude,
            isRead: false,
            createdAt: now,
          ),
        );

        final payload = inserted.copyWith(hazardEvent: event);
        createdAlerts.add(payload);

        final channel = channelForUser(sub.authUserId);
        await session.messages.postMessage(channel, payload);
      }
    }

    final msg =
        'Alert pipeline complete: events=${events.length}, '
        'activeSubs=${subscriptions.length}, alertsCreated=${createdAlerts.length}';
    session.log(msg);
    stdout.writeln('[Alerty] $msg');
    return createdAlerts;
  }
}

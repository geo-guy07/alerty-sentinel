import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import 'alert_pipeline_service.dart';

/// Authenticated endpoint for reading alert history and streaming live alerts.
class AlertEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Returns the signed-in user's alerts ordered newest first.
  Future<List<Alert>> myAlerts(Session session, {int? limit}) async {
    final authUserId = session.authenticated!.authUserId;
    final safeLimit = (limit ?? 50).clamp(1, 200);

    return Alert.db.find(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      orderBy: (t) => t.createdAt.desc(),
      limit: safeLimit,
      include: Alert.include(hazardEvent: HazardEvent.include()),
    );
  }

  /// Marks an alert belonging to the signed-in user as read.
  Future<bool> markAsRead(Session session, int alertId) async {
    final authUserId = session.authenticated!.authUserId;
    final existing = await Alert.db.findById(session, alertId);
    if (existing == null || existing.authUserId != authUserId) {
      return false;
    }
    if (existing.isRead) return true;

    await Alert.db.updateRow(session, existing.copyWith(isRead: true));
    return true;
  }

  /// Streams live [Alert] objects pushed to the signed-in user in real time.
  Stream<Alert> watchAlerts(Session session) async* {
    final authUserId = session.authenticated!.authUserId;
    final channel = AlertPipelineService.channelForUser(authUserId);
    final stream = session.messages.createStream<Alert>(channel);

    await for (final alert in stream) {
      yield alert;
    }
  }
}

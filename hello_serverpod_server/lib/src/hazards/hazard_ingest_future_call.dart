import 'package:serverpod/serverpod.dart';

import 'hazard_ingest_service.dart';

/// Recurring Serverpod FutureCall that polls USGS every 10 minutes.
class HazardIngestFutureCall extends FutureCall {
  /// Stable identifier used to avoid duplicate recurring schedules on restart.
  static const jobIdentifier = 'usgs-hazard-ingest';

  /// Interval between automatic USGS ingestion runs.
  static const ingestInterval = Duration(minutes: 10);

  /// Executes one USGS ingestion cycle and logs summary metrics.
  Future<void> ingest(Session session) async {
    try {
      final summary = await HazardIngestService().ingestFromUsgs(session);
      session.log(
        'HazardIngestFutureCall finished: '
        'new=${summary.insertedCount}, skipped=${summary.skippedCount}',
      );
    } catch (e, stackTrace) {
      session.log(
        'HazardIngestFutureCall failed; will retry on next scheduled run.',
        level: LogLevel.warning,
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }
}

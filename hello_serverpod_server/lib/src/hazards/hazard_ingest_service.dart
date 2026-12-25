import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../alerts/alert_pipeline_service.dart';
import '../generated/protocol.dart';
import 'usgs_service.dart';

/// Result summary from a single hazard ingestion pass.
class IngestSummary {
  const IngestSummary({
    required this.fetchedCount,
    required this.insertedEvents,
    required this.skippedCount,
  });

  final int fetchedCount;
  final List<HazardEvent> insertedEvents;
  final int skippedCount;

  int get insertedCount => insertedEvents.length;
}

/// Idempotently ingests hazard events from external feeds into PostgreSQL.
class HazardIngestService {
  HazardIngestService({UsgsService? usgsService})
    : _usgsService = usgsService ?? UsgsService();

  final UsgsService _usgsService;

  /// Cache group invalidated when new hazard events are stored.
  static const nearbyCacheGroup = 'nearby-hazards';

  /// Fetches earthquakes from USGS, skips existing `externalId` rows,
  /// inserts new events, and returns an [IngestSummary].
  Future<IngestSummary> ingestFromUsgs(Session session) async {
    final fetched = await _usgsService.fetchEarthquakes();
    if (fetched.isEmpty) {
      session.log('USGS ingestion complete: fetched=0, inserted=0, skipped=0');
      return const IngestSummary(
        fetchedCount: 0,
        insertedEvents: [],
        skippedCount: 0,
      );
    }

    final externalIds = fetched.map((e) => e.externalId).toSet();
    final existing = await HazardEvent.db.find(
      session,
      where: (t) => t.externalId.inSet(externalIds),
    );
    final existingIds = existing.map((e) => e.externalId).toSet();

    final toInsert = fetched
        .where((e) => !existingIds.contains(e.externalId))
        .toList();

    final inserted = toInsert.isEmpty
        ? <HazardEvent>[]
        : await HazardEvent.db.insert(session, toInsert);

    final skipped = fetched.length - inserted.length;
    var alertsCreated = 0;
    if (inserted.isNotEmpty) {
      await session.caches.local.invalidateGroup(nearbyCacheGroup);
      final alerts = await AlertPipelineService().dispatchForEvents(
        session,
        inserted,
      );
      alertsCreated = alerts.length;
    }

    final message =
        'USGS ingestion complete: '
        'fetched=${fetched.length}, inserted=${inserted.length}, '
        'skipped=$skipped, alertsCreated=$alertsCreated';
    session.log(message);
    stdout.writeln('[Alerty] $message');

    return IngestSummary(
      fetchedCount: fetched.length,
      insertedEvents: inserted,
      skippedCount: skipped,
    );
  }
}

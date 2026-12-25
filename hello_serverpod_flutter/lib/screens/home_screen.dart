// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../state/alerty_state.dart';
import '../theme/alerty_theme.dart';

/// Home view: hyperlocal risk card, OpenStreetMap hazard map, and recent events.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  HazardEvent? _selectedEvent;
  double? _lastCenteredLat;
  double? _lastCenteredLng;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertyState>();
    final center = LatLng(state.latitude, state.longitude);

    if (_lastCenteredLat != state.latitude ||
        _lastCenteredLng != state.longitude) {
      _lastCenteredLat = state.latitude;
      _lastCenteredLng = state.longitude;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(center, 5.5);
        } catch (_) {}
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      _RiskSummaryCard(state: state),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _HazardMapCard(
                          state: state,
                          mapController: _mapController,
                          selectedEvent: _selectedEvent,
                          onSelectEvent: (e) =>
                              setState(() => _selectedEvent = e),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: _RecentEventsPanel(
                    state: state,
                    onTapEvent: (e) {
                      setState(() => _selectedEvent = e);
                      _mapController.move(LatLng(e.latitude, e.longitude), 7.0);
                    },
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: state.refreshDashboard,
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              _RiskSummaryCard(state: state),
              const SizedBox(height: 12),
              SizedBox(
                height: 320,
                child: _HazardMapCard(
                  state: state,
                  mapController: _mapController,
                  selectedEvent: _selectedEvent,
                  onSelectEvent: (e) => setState(() => _selectedEvent = e),
                ),
              ),
              const SizedBox(height: 12),
              _RecentEventsPanel(
                state: state,
                shrinkWrap: true,
                onTapEvent: (e) {
                  setState(() => _selectedEvent = e);
                  _mapController.move(LatLng(e.latitude, e.longitude), 7.0);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RiskSummaryCard extends StatelessWidget {
  const _RiskSummaryCard({required this.state});

  final AlertyState state;

  @override
  Widget build(BuildContext context) {
    final risk = state.riskResult;
    final level = risk?.level ?? 'Loading';
    final color = risk == null
        ? AlertyTheme.accent
        : AlertyTheme.colorForLevel(level);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.14),
                    border: Border.all(color: color, width: 2.5),
                  ),
                  child: Center(
                    child: Text(
                      risk == null ? '--' : '${risk.score}',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$level Risk'.toUpperCase(),
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Refresh hazards & risk',
                            onPressed: state.isLoadingDashboard
                                ? null
                                : state.refreshDashboard,
                            icon: state.isLoadingDashboard
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        risk?.advice ??
                            'Fetching live earthquakes and weather...',
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.35,
                          color: AlertyTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (risk != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetricChip(
                    icon: Icons.public_rounded,
                    label:
                        'Quakes: ${risk.nearbyEventCount} (score ${risk.earthquakeScore})',
                  ),
                  _MetricChip(
                    icon: Icons.thermostat_rounded,
                    label: risk.apparentTemperatureC != null
                        ? 'Temp ${risk.temperatureC!.toStringAsFixed(1)}°C • Feels ${risk.apparentTemperatureC!.toStringAsFixed(1)}°C (heat ${risk.heatScore})'
                        : 'Heat score ${risk.heatScore}',
                  ),
                  _MetricChip(
                    icon: Icons.my_location_rounded,
                    label:
                        '${state.latitude.toStringAsFixed(2)}, ${state.longitude.toStringAsFixed(2)} • ${state.radiusKm.round()} km',
                  ),
                ],
              ),
            ],
            if (state.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                state.errorMessage!,
                style: const TextStyle(
                  color: AlertyTheme.riskSevere,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AlertyTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AlertyTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AlertyTheme.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11.5,
              color: AlertyTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HazardMapCard extends StatelessWidget {
  const _HazardMapCard({
    required this.state,
    required this.mapController,
    required this.selectedEvent,
    required this.onSelectEvent,
  });

  final AlertyState state;
  final MapController mapController;
  final HazardEvent? selectedEvent;
  final ValueChanged<HazardEvent?> onSelectEvent;

  @override
  Widget build(BuildContext context) {
    final center = LatLng(state.latitude, state.longitude);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 5.5,
              onTap: (_, _) => onSelectEvent(null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app.alerty.sentinel',
              ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: center,
                    radius: state.radiusKm * 1000,
                    useRadiusInMeter: true,
                    color: AlertyTheme.accent.withValues(alpha: 0.10),
                    borderColor: AlertyTheme.accent.withValues(alpha: 0.65),
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 34,
                    height: 34,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AlertyTheme.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: const Icon(
                        Icons.person_pin_circle_rounded,
                        color: Color(0xFF04131E),
                        size: 20,
                      ),
                    ),
                  ),
                  for (final event in state.nearbyEvents)
                    Marker(
                      point: LatLng(event.latitude, event.longitude),
                      width: _markerSize(event.magnitude),
                      height: _markerSize(event.magnitude),
                      child: GestureDetector(
                        onTap: () => onSelectEvent(event),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AlertyTheme.colorForMagnitude(
                              event.magnitude,
                            ).withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Center(
                            child: Text(
                              event.magnitude.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (selectedEvent != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Card(
                color: AlertyTheme.surface.withValues(alpha: 0.95),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      _MagBadge(magnitude: selectedEvent!.magnitude),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              selectedEvent!.place,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${selectedEvent!.source.toUpperCase()} • ${_formatAgo(selectedEvent!.occurredAt)}'
                              '${selectedEvent!.depthKm != null ? ' • Depth ${selectedEvent!.depthKm!.toStringAsFixed(1)} km' : ''}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AlertyTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => onSelectEvent(null),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _markerSize(double mag) => (22.0 + mag * 3.2).clamp(24.0, 44.0);
}

class _RecentEventsPanel extends StatelessWidget {
  const _RecentEventsPanel({
    required this.state,
    required this.onTapEvent,
    this.shrinkWrap = false,
  });

  final AlertyState state;
  final ValueChanged<HazardEvent> onTapEvent;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final events = state.nearbyEvents;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Nearby Earthquakes (${events.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  'Last ${state.lookbackHours}h',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AlertyTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (events.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'No earthquakes within ${state.radiusKm.round()} km in the last ${state.lookbackHours}h.\nTry widening your radius in Settings or simulate one as Admin.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AlertyTheme.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else if (shrinkWrap)
              ...events
                  .take(25)
                  .map(
                    (e) => _EventTile(event: e, onTap: () => onTapEvent(e)),
                  )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final e = events[index];
                    return _EventTile(event: e, onTap: () => onTapEvent(e));
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event, required this.onTap});

  final HazardEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Row(
          children: [
            _MagBadge(magnitude: event.magnitude),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatAgo(event.occurredAt)} • ${event.source.toUpperCase()}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AlertyTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AlertyTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _MagBadge extends StatelessWidget {
  const _MagBadge({required this.magnitude});

  final double magnitude;

  @override
  Widget build(BuildContext context) {
    final color = AlertyTheme.colorForMagnitude(magnitude);
    return Container(
      width: 46,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Center(
        child: Text(
          'M${magnitude.toStringAsFixed(1)}',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}

String _formatAgo(DateTime dt) {
  final diff = DateTime.now().toUtc().difference(dt.toUtc());
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 48) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

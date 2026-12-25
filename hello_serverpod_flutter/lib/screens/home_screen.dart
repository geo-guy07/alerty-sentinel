import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../state/alerty_state.dart';
import '../theme/alerty_theme.dart';

/// Home view: hyperlocal risk gauge, English/Local map switcher, and recent events.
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
  double _minFilterMag = 0.0;

  void _recenter(LatLng target, {double zoom = 5.6}) {
    try {
      _mapController.move(target, zoom);
    } catch (_) {}
  }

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
        _recenter(center);
      });
    }

    final filteredEvents = state.nearbyEvents
        .where((e) => e.magnitude >= _minFilterMag)
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 960;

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
                          events: filteredEvents,
                          mapController: _mapController,
                          selectedEvent: _selectedEvent,
                          onSelectEvent: (e) =>
                              setState(() => _selectedEvent = e),
                          onRecenter: () => _recenter(center),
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
                    events: filteredEvents,
                    selectedEvent: _selectedEvent,
                    minFilterMag: _minFilterMag,
                    onFilterChanged: (v) => setState(() => _minFilterMag = v),
                    onTapEvent: (e) {
                      setState(() => _selectedEvent = e);
                      _recenter(LatLng(e.latitude, e.longitude), zoom: 7.2);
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
                height: 360,
                child: _HazardMapCard(
                  state: state,
                  events: filteredEvents,
                  mapController: _mapController,
                  selectedEvent: _selectedEvent,
                  onSelectEvent: (e) => setState(() => _selectedEvent = e),
                  onRecenter: () => _recenter(center),
                ),
              ),
              const SizedBox(height: 12),
              _RecentEventsPanel(
                state: state,
                events: filteredEvents,
                selectedEvent: _selectedEvent,
                minFilterMag: _minFilterMag,
                onFilterChanged: (v) => setState(() => _minFilterMag = v),
                shrinkWrap: true,
                onTapEvent: (e) {
                  setState(() => _selectedEvent = e);
                  _recenter(LatLng(e.latitude, e.longitude), zoom: 7.2);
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

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.14),
            AlertyTheme.surface,
            AlertyTheme.surfaceElevated,
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 78,
                  height: 78,
                  child: CustomPaint(
                    painter: _RiskArcPainter(
                      score: risk?.score ?? 0,
                      color: color,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            risk == null ? '--' : '${risk.score}',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: color,
                              height: 1.0,
                            ),
                          ),
                          const Text(
                            '/100',
                            style: TextStyle(
                              fontSize: 10,
                              color: AlertyTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: color.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              '$level RISK'.toUpperCase(),
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 0.9,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (risk?.apparentTemperatureC != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AlertyTheme.surfaceElevated,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AlertyTheme.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.thermostat_rounded,
                                    size: 13,
                                    color: AlertyTheme.accent,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${risk!.temperatureC!.toStringAsFixed(1)}°C (feels ${risk.apparentTemperatureC!.toStringAsFixed(1)}°C)',
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 11,
                                      color: AlertyTheme.textPrimary,
                                    ),
                                  ),
                                ],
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
                      const SizedBox(height: 8),
                      Text(
                        risk?.advice ??
                            'Fetching live earthquakes and Open-Meteo weather...',
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.38,
                          color: AlertyTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (risk != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _SubScoreBar(
                      label: 'Seismic (${risk.nearbyEventCount} events)',
                      score: risk.earthquakeScore,
                      color: AlertyTheme.colorForMagnitude(
                        risk.maxMagnitude ?? 2.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _SubScoreBar(
                      label: 'Heat Stress',
                      score: risk.heatScore,
                      color: risk.heatScore >= 55
                          ? AlertyTheme.riskSevere
                          : (risk.heatScore >= 30
                                ? AlertyTheme.riskModerate
                                : AlertyTheme.riskLow),
                    ),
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

class _RiskArcPainter extends CustomPainter {
  _RiskArcPainter({required this.score, required this.color});

  final int score;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 5;
    const startAngle = -math.pi * 0.8;
    const fullSweep = math.pi * 1.6;

    final trackPaint = Paint()
      ..color = AlertyTheme.border
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      fullSweep,
      false,
      trackPaint,
    );

    final fillPaint = Paint()
      ..color = color
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final sweep = fullSweep * (score.clamp(0, 100) / 100.0);
    if (sweep > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RiskArcPainter oldDelegate) =>
      oldDelegate.score != score || oldDelegate.color != color;
}

class _SubScoreBar extends StatelessWidget {
  const _SubScoreBar({
    required this.label,
    required this.score,
    required this.color,
  });

  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AlertyTheme.bg.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AlertyTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AlertyTheme.textMuted,
                ),
              ),
              const Spacer(),
              Text(
                '$score%',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: score.clamp(0, 100) / 100.0,
              minHeight: 5,
              backgroundColor: AlertyTheme.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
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
    required this.events,
    required this.mapController,
    required this.selectedEvent,
    required this.onSelectEvent,
    required this.onRecenter,
  });

  final AlertyState state;
  final List<HazardEvent> events;
  final MapController mapController;
  final HazardEvent? selectedEvent;
  final ValueChanged<HazardEvent?> onSelectEvent;
  final VoidCallback onRecenter;

  @override
  Widget build(BuildContext context) {
    final center = LatLng(state.latitude, state.longitude);
    final style = state.mapTileStyle;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 5.6,
              onTap: (_, _) => onSelectEvent(null),
            ),
            children: [
              TileLayer(
                key: ValueKey('base-${style.name}'),
                urlTemplate: style.urlTemplate,
                userAgentPackageName: 'app.alerty.sentinel',
                maxNativeZoom: style == MapTileStyle.localOsm ? 19 : 16,
              ),
              if (style.overlayUrlTemplate != null)
                TileLayer(
                  key: ValueKey('overlay-${style.name}'),
                  urlTemplate: style.overlayUrlTemplate!,
                  userAgentPackageName: 'app.alerty.sentinel',
                  maxNativeZoom: 16,
                ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: center,
                    radius: state.radiusKm * 1000,
                    useRadiusInMeter: true,
                    color: AlertyTheme.accent.withValues(alpha: 0.08),
                    borderColor: AlertyTheme.accent.withValues(alpha: 0.7),
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AlertyTheme.accent.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AlertyTheme.accent,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: const Icon(
                            Icons.my_location_rounded,
                            color: Color(0xFF04131E),
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final event in events)
                    Marker(
                      point: LatLng(event.latitude, event.longitude),
                      width: _markerSize(event.magnitude) + 8,
                      height: _markerSize(event.magnitude) + 8,
                      child: GestureDetector(
                        onTap: () => onSelectEvent(event),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AlertyTheme.colorForMagnitude(
                              event.magnitude,
                            ).withValues(alpha: 0.26),
                          ),
                          child: Center(
                            child: Container(
                              width: _markerSize(event.magnitude),
                              height: _markerSize(event.magnitude),
                              decoration: BoxDecoration(
                                color: AlertyTheme.colorForMagnitude(
                                  event.magnitude,
                                ).withValues(alpha: 0.92),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedEvent?.id == event.id
                                      ? AlertyTheme.accent
                                      : Colors.white,
                                  width: selectedEvent?.id == event.id
                                      ? 2.5
                                      : 1.5,
                                ),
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
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Top-left quick city jump bar
          Positioned(
            top: 10,
            left: 10,
            child: _FrostedBar(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.explore_rounded,
                    size: 15,
                    color: AlertyTheme.accent,
                  ),
                  const SizedBox(width: 6),
                  _CityJumpButton(
                    label: 'Gwalior',
                    onTap: () => state.setManualLocation(26.2183, 78.1828),
                  ),
                  _CityJumpButton(
                    label: 'Tokyo',
                    onTap: () => state.setManualLocation(35.6762, 139.6503),
                  ),
                  _CityJumpButton(
                    label: 'SF',
                    onTap: () => state.setManualLocation(37.7749, -122.4194),
                  ),
                ],
              ),
            ),
          ),

          // Top-right Map Language / Style switcher & zoom controls
          Positioned(
            top: 10,
            right: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _FrostedBar(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.translate_rounded,
                        size: 14,
                        color: AlertyTheme.accent,
                      ),
                      const SizedBox(width: 6),
                      for (final option in MapTileStyle.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => state.setMapTileStyle(option),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: style == option
                                    ? AlertyTheme.accent
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                option.shortLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: style == option
                                      ? const Color(0xFF04131E)
                                      : AlertyTheme.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _FrostedBar(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MapIconBtn(
                        icon: Icons.add,
                        tooltip: 'Zoom in',
                        onTap: () {
                          final cam = mapController.camera;
                          mapController.move(cam.center, cam.zoom + 1);
                        },
                      ),
                      _MapIconBtn(
                        icon: Icons.remove,
                        tooltip: 'Zoom out',
                        onTap: () {
                          final cam = mapController.camera;
                          mapController.move(cam.center, cam.zoom - 1);
                        },
                      ),
                      _MapIconBtn(
                        icon: Icons.my_location_rounded,
                        tooltip: 'Recenter on monitored point',
                        onTap: onRecenter,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom-left legend (shown when no event card covers it)
          if (selectedEvent == null)
            Positioned(
              left: 10,
              bottom: 10,
              child: _FrostedBar(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    _LegendDot(color: AlertyTheme.riskLow, label: '<3'),
                    SizedBox(width: 8),
                    _LegendDot(color: AlertyTheme.riskModerate, label: '3+'),
                    SizedBox(width: 8),
                    _LegendDot(color: AlertyTheme.riskHigh, label: '4.5+'),
                    SizedBox(width: 8),
                    _LegendDot(color: AlertyTheme.riskSevere, label: '6+'),
                  ],
                ),
              ),
            ),

          if (selectedEvent != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Card(
                color: AlertyTheme.surface.withValues(alpha: 0.96),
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

  double _markerSize(double mag) => (22.0 + mag * 3.0).clamp(24.0, 42.0);
}

class _FrostedBar extends StatelessWidget {
  const _FrostedBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AlertyTheme.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AlertyTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CityJumpButton extends StatelessWidget {
  const _CityJumpButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AlertyTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _MapIconBtn extends StatelessWidget {
  const _MapIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 17, color: AlertyTheme.textPrimary),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10.5,
            color: AlertyTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _RecentEventsPanel extends StatelessWidget {
  const _RecentEventsPanel({
    required this.state,
    required this.events,
    required this.selectedEvent,
    required this.minFilterMag,
    required this.onFilterChanged,
    required this.onTapEvent,
    this.shrinkWrap = false,
  });

  final AlertyState state;
  final List<HazardEvent> events;
  final HazardEvent? selectedEvent;
  final double minFilterMag;
  final ValueChanged<double> onFilterChanged;
  final ValueChanged<HazardEvent> onTapEvent;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final userCenter = LatLng(state.latitude, state.longitude);
    const distanceCalc = Distance();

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
            Wrap(
              spacing: 6,
              children: [
                _FilterPill(
                  label: 'All',
                  selected: minFilterMag == 0.0,
                  onTap: () => onFilterChanged(0.0),
                ),
                _FilterPill(
                  label: 'M2.5+',
                  selected: minFilterMag == 2.5,
                  onTap: () => onFilterChanged(2.5),
                ),
                _FilterPill(
                  label: 'M4.5+',
                  selected: minFilterMag == 4.5,
                  onTap: () => onFilterChanged(4.5),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (events.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'No earthquakes matching filter within ${state.radiusKm.round()} km.\nTry widening your radius in Settings or switching city above.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AlertyTheme.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else if (shrinkWrap)
              ...events.take(25).map((e) {
                final km = distanceCalc.as(
                  LengthUnit.Kilometer,
                  userCenter,
                  LatLng(e.latitude, e.longitude),
                );
                return _EventTile(
                  event: e,
                  distanceKm: km,
                  selected: selectedEvent?.id == e.id,
                  onTap: () => onTapEvent(e),
                );
              })
            else
              Expanded(
                child: ListView.builder(
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final e = events[index];
                    final km = distanceCalc.as(
                      LengthUnit.Kilometer,
                      userCenter,
                      LatLng(e.latitude, e.longitude),
                    );
                    return _EventTile(
                      event: e,
                      distanceKm: km,
                      selected: selectedEvent?.id == e.id,
                      onTap: () => onTapEvent(e),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AlertyTheme.accent : AlertyTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AlertyTheme.accent : AlertyTheme.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? const Color(0xFF04131E) : AlertyTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.event,
    required this.distanceKm,
    required this.selected,
    required this.onTap,
  });

  final HazardEvent event;
  final double distanceKm;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSimulated = event.source == 'simulation';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: selected
            ? AlertyTheme.accent.withValues(alpha: 0.10)
            : AlertyTheme.surfaceElevated.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AlertyTheme.accent : AlertyTheme.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
          child: Row(
            children: [
              _MagBadge(magnitude: event.magnitude),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.place,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (isSimulated)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AlertyTheme.riskSevere.withValues(
                                alpha: 0.2,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'SIM',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: AlertyTheme.riskSevere,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${distanceKm.toStringAsFixed(0)} km away • ${_formatAgo(event.occurredAt)}',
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
      width: 48,
      height: 38,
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

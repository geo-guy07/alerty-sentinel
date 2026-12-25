// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/alerty_state.dart';
import '../theme/alerty_theme.dart';

/// Location & alert subscription settings screen.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  double _radiusKm = 250.0;
  double _minMag = 2.5;
  bool _syncedFromState = false;

  @override
  void initState() {
    super.initState();
    _latController = TextEditingController();
    _lngController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_syncedFromState) {
      final state = context.read<AlertyState>();
      _latController.text = state.latitude.toStringAsFixed(4);
      _lngController.text = state.longitude.toStringAsFixed(4);
      _radiusKm = state.radiusKm.clamp(25.0, 2000.0);
      _minMag = state.minMagnitude.clamp(1.0, 7.0);
      _syncedFromState = true;
    }
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _useGps() async {
    final state = context.read<AlertyState>();
    final msg = await state.useCurrentGpsLocation();
    if (!mounted) return;
    _latController.text = state.latitude.toStringAsFixed(4);
    _lngController.text = state.longitude.toStringAsFixed(4);
    if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Updated location from GPS.')),
      );
    }
  }

  void _applyPreset(String label, double lat, double lng) {
    _latController.text = lat.toStringAsFixed(4);
    _lngController.text = lng.toStringAsFixed(4);
    context.read<AlertyState>().setManualLocation(lat, lng);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Location set to $label')),
    );
  }

  Future<void> _saveSubscription() async {
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    if (lat == null ||
        lng == null ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter valid latitude (-90..90) and longitude (-180..180).',
          ),
          backgroundColor: AlertyTheme.riskSevere,
        ),
      );
      return;
    }

    final ok = await context.read<AlertyState>().saveSubscription(
      lat: lat,
      lng: lng,
      radius: _radiusKm,
      minMag: _minMag,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Alert subscription saved (${_radiusKm.round()} km, M${_minMag.toStringAsFixed(1)}+).'
              : 'Could not save subscription.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertyState>();
    final isSubscribed = state.subscription != null;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Monitored Location & Alerts',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Spacer(),
                        Chip(
                          label: Text(
                            isSubscribed ? 'Active' : 'Not Subscribed',
                          ),
                          backgroundColor: isSubscribed
                              ? AlertyTheme.riskLow.withValues(alpha: 0.18)
                              : AlertyTheme.surfaceElevated,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _useGps,
                          icon: const Icon(Icons.gps_fixed_rounded, size: 18),
                          label: const Text('Use GPS'),
                        ),
                        ActionChip(
                          label: const Text('Gwalior'),
                          onPressed: () =>
                              _applyPreset('Gwalior', 26.2183, 78.1828),
                        ),
                        ActionChip(
                          label: const Text('San Francisco'),
                          onPressed: () =>
                              _applyPreset('San Francisco', 37.7749, -122.4194),
                        ),
                        ActionChip(
                          label: const Text('Tokyo'),
                          onPressed: () =>
                              _applyPreset('Tokyo', 35.6762, 139.6503),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _latController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Latitude',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _lngController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Longitude',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Map Language & Style',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final style in MapTileStyle.values)
                          ChoiceChip(
                            label: Text(
                              '${style.shortLabel} — ${style.description}',
                            ),
                            selected: state.mapTileStyle == style,
                            onSelected: (_) => state.setMapTileStyle(style),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Alert Radius: ${_radiusKm.round()} km',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: _radiusKm,
                      min: 25,
                      max: 2000,
                      divisions: 79,
                      label: '${_radiusKm.round()} km',
                      onChanged: (v) => setState(() => _radiusKm = v),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Minimum Magnitude: M ${_minMag.toStringAsFixed(1)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: _minMag,
                      min: 1.0,
                      max: 7.0,
                      divisions: 24,
                      label: 'M ${_minMag.toStringAsFixed(1)}',
                      onChanged: (v) => setState(() => _minMag = v),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: state.isSavingSubscription
                                ? null
                                : _saveSubscription,
                            icon: const Icon(
                              Icons.notifications_active_outlined,
                            ),
                            label: Text(
                              state.isSavingSubscription
                                  ? 'Saving...'
                                  : 'Save Subscription',
                            ),
                          ),
                        ),
                        if (isSubscribed) ...[
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: state.isSavingSubscription
                                ? null
                                : () async {
                                    await state.unsubscribe();
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Subscription paused.'),
                                      ),
                                    );
                                  },
                            child: const Text('Unsubscribe'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: Icon(
                  state.isAdmin
                      ? Icons.admin_panel_settings_rounded
                      : Icons.verified_user_outlined,
                  color: AlertyTheme.accent,
                ),
                title: Text(
                  state.isAdmin ? 'Signed in (Admin Scope)' : 'Signed in',
                ),
                subtitle: Text(
                  'User ID: ${state.subscription?.authUserId ?? "active"}',
                ),
                trailing: OutlinedButton.icon(
                  onPressed: state.signOut,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Sign out'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

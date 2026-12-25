// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/alerty_state.dart';
import '../theme/alerty_theme.dart';

/// Admin-only earthquake simulator powered by `AdminEndpoint.simulateEarthquake`.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  late final TextEditingController _placeController;
  double _magnitude = 5.8;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _latController = TextEditingController();
    _lngController = TextEditingController();
    _placeController = TextEditingController(text: 'Demo Fault Zone');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = context.read<AlertyState>();
      _latController.text = (state.latitude + 0.03).toStringAsFixed(4);
      _lngController.text = (state.longitude + 0.03).toStringAsFixed(4);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  Future<void> _simulate() async {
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
          content: Text('Enter valid simulation coordinates.'),
          backgroundColor: AlertyTheme.riskSevere,
        ),
      );
      return;
    }

    final event = await context.read<AlertyState>().simulateEarthquake(
      lat: lat,
      lng: lng,
      magnitude: _magnitude,
      place: _placeController.text.trim(),
    );
    if (!mounted) return;
    if (event != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Simulated ${event.title} — alert pipeline triggered!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertyState>();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AlertyTheme.riskHigh,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Admin Hazard Simulator',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Protected by Serverpod Scope.admin. Inserts a synthetic HazardEvent, invalidates local caches, matches active subscriptions, and streams live alerts to connected clients.',
                      style: TextStyle(
                        color: AlertyTheme.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _latController,
                            decoration: const InputDecoration(
                              labelText: 'Latitude',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _lngController,
                            decoration: const InputDecoration(
                              labelText: 'Longitude',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _placeController,
                      decoration: const InputDecoration(
                        labelText: 'Epicenter Description',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('Moderate (M4.2)'),
                          onPressed: () => setState(() {
                            _magnitude = 4.2;
                            _placeController.text = 'Regional Tremor Demo';
                          }),
                        ),
                        ActionChip(
                          label: const Text('Strong (M5.8)'),
                          onPressed: () => setState(() {
                            _magnitude = 5.8;
                            _placeController.text = 'Demo Fault Zone';
                          }),
                        ),
                        ActionChip(
                          label: const Text('Major (M7.1)'),
                          onPressed: () => setState(() {
                            _magnitude = 7.1;
                            _placeController.text = 'Major Rupture Demo';
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Simulated Magnitude: M ${_magnitude.toStringAsFixed(1)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Slider(
                      value: _magnitude,
                      min: 2.0,
                      max: 8.5,
                      divisions: 65,
                      label: 'M ${_magnitude.toStringAsFixed(1)}',
                      onChanged: (v) => setState(() => _magnitude = v),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AlertyTheme.riskSevere,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: state.isSimulating ? null : _simulate,
                      icon: state.isSimulating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.bolt_rounded),
                      label: Text(
                        state.isSimulating
                            ? 'Simulating & Dispatching Alerts...'
                            : 'Simulate Earthquake Now',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../state/alerty_state.dart';
import '../theme/alerty_theme.dart';

/// Live alerts screen fed by Serverpod's WebSocket stream + history.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertyState>();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Live Alerts (${state.alerts.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (state.isStreamConnected
                                  ? AlertyTheme.riskLow
                                  : AlertyTheme.riskModerate)
                              .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: state.isStreamConnected
                              ? AlertyTheme.riskLow
                              : AlertyTheme.riskModerate,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          state.isStreamConnected
                              ? 'Stream live'
                              : 'Reconnecting...',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: state.isStreamConnected
                                ? AlertyTheme.riskLow
                                : AlertyTheme.riskModerate,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Refresh alerts',
                    onPressed: state.loadAlerts,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.alerts.isEmpty
                    ? const Card(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'No alerts yet.\nSave a subscription in Settings, then ingest or simulate a nearby earthquake to see live WebSocket alerts appear here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AlertyTheme.textMuted),
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: state.alerts.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final alert = state.alerts[index];
                          final color = AlertyTheme.colorForMagnitude(
                            alert.magnitude,
                          );
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: alert.isRead
                                    ? AlertyTheme.border
                                    : color.withValues(alpha: 0.7),
                                width: alert.isRead ? 1 : 1.5,
                              ),
                            ),
                            child: ListTile(
                              onTap: alert.id == null || alert.isRead
                                  ? null
                                  : () => state.markAlertRead(alert.id!),
                              leading: CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.18),
                                child: Text(
                                  alert.magnitude.toStringAsFixed(1),
                                  style: GoogleFonts.jetBrainsMono(
                                    color: color,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              title: Text(
                                alert.title,
                                style: TextStyle(
                                  fontWeight: alert.isRead
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${alert.message}\n${_formatUtc(alert.createdAt)}',
                                style: const TextStyle(
                                  color: AlertyTheme.textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                              isThreeLine: true,
                              trailing: alert.isRead
                                  ? const Icon(
                                      Icons.done_all_rounded,
                                      size: 18,
                                      color: AlertyTheme.textMuted,
                                    )
                                  : TextButton(
                                      onPressed: alert.id == null
                                          ? null
                                          : () =>
                                                state.markAlertRead(alert.id!),
                                      child: const Text('Mark read'),
                                    ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatUtc(DateTime dt) {
    final local = dt.toLocal();
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${pad(local.month)}-${pad(local.day)} '
        '${pad(local.hour)}:${pad(local.minute)}:${pad(local.second)}';
  }
}

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../state/alerty_state.dart';
import '../theme/alerty_theme.dart';

/// Sign-in / registration screen backed by Serverpod Auth IDP + demo shortcuts.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isQuickSigningIn = false;

  Future<void> _quickLogin(String email, String password) async {
    setState(() => _isQuickSigningIn = true);
    final err = await context.read<AlertyState>().signInWithEmailPassword(
      email,
      password,
    );
    if (!mounted) return;
    setState(() => _isQuickSigningIn = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AlertyTheme.riskSevere),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.4, -0.7),
            radius: 1.4,
            colors: [Color(0xFF12263F), AlertyTheme.bg],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AlertyTheme.riskHigh.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AlertyTheme.riskHigh.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Icon(
                          Icons.sensors_rounded,
                          color: AlertyTheme.riskHigh,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ALERTY',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              color: AlertyTheme.textPrimary,
                            ),
                          ),
                          const Text(
                            'Hazard alerts, near you.',
                            style: TextStyle(
                              color: AlertyTheme.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: SignInWidget(
                        client: client,
                        onAuthenticated: () {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Signed in to Alerty.'),
                            ),
                          );
                        },
                        onError: (error) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Sign-in error: $error'),
                              backgroundColor: AlertyTheme.riskSevere,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Instant Demo Accounts',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AlertyTheme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _isQuickSigningIn
                                      ? null
                                      : () => _quickLogin(
                                          'user@alerty.app',
                                          'AlertyUser2026!',
                                        ),
                                  icon: const Icon(
                                    Icons.person_outline,
                                    size: 18,
                                  ),
                                  label: const Text('Demo User'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: _isQuickSigningIn
                                      ? null
                                      : () => _quickLogin(
                                          'admin@alerty.app',
                                          'AlertyAdmin2026!',
                                        ),
                                  icon: const Icon(
                                    Icons.admin_panel_settings_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Demo Admin'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

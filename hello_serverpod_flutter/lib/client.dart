import 'dart:async';

import 'package:hello_serverpod_client/hello_serverpod_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

/// Global generated Serverpod client configured with auth session management.
late final Client client;

/// Initializes [client] using `SERVER_URL` or `assets/config.json` and restores
/// any persisted JWT auth session.
Future<void> initializeClient() async {
  final url = await getServerUrl();
  client = Client(url)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
  await client.auth.initialize();
}

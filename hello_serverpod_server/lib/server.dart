import 'dart:async';
import 'dart:io';

import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:serverpod_cloud_storage/serverpod_cloud_storage.dart';

import 'src/auth/auth_bootstrap.dart';
import 'src/cache_busting.dart';
import 'src/generated/serverpod.dart';
import 'src/hazards/hazard_ingest_future_call.dart';
import 'src/hazards/hazard_ingest_service.dart';
import 'src/middleware/rate_limit_middleware.dart';
import 'src/web/routes/app_config_route.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod. The generated Serverpod class is already connected
  // with your project's generated code.
  final pod = Serverpod(args);

  // Configure JWT + Email authentication via Serverpod Auth IDP.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      ServerpodCloudEmailIdpConfig(appDisplayName: 'Alerty'),
    ],
  );

  // Protect public hazard endpoints from abusive bursts.
  pod.server.addMiddleware(RateLimitMiddleware().call);

  // Serve all files in the web/static relative directory under /web.
  // These are used by the default web page.
  pod.webServer.addRoute(
    StaticRoute.withCacheBusting(cacheBustingConfig),
    cacheBustingConfig.mountPrefix,
  );

  // Setup the app config route.
  // We build this configuration based on the servers api url and serve it to
  // the flutter app.
  pod.webServer.addRoute(
    AppConfigRoute(apiConfig: pod.config.apiServer),
    '/assets/assets/config.json',
  );

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under /.
    pod.webServer.addRoute(
      FlutterRoute(
        appDir,
        // If building the Flutter app with WASM, set the below parameter to
        // true and add the --wasm flag to the flutter build command.
        enableWasmHeaders: false,
      ),
      '/',
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    final defaultRoute = StaticRoute.file(
      File(
        Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
      ),
    );

    pod.webServer.addMiddleware(
      FallbackMiddleware(
        fallback: defaultRoute,
        on: (response) => response.statusCode == 404,
      ).call,
      '/',
    );

    pod.webServer.addRoute(
      defaultRoute,
      '/**',
    );
  }

  // Configure cloud storage.
  // This setup works with Serverpod Cloud without extra configuration.
  // If you want to use a custom provider for cloud storage, replace these
  // with your preferred provider.
  pod.addCloudStorage(
    await ServerpodCloudProvider.private(
      fallback: () => DatabaseCloudStorage('private'),
    ),
  );
  pod.addCloudStorage(
    await ServerpodCloudProvider.public(
      fallback: () => DatabaseCloudStorage('public'),
    ),
  );

  // Start the server.
  await pod.start();

  // Seed demo user + admin accounts and schedule USGS ingestion (skips maintenance/test).
  if (pod.runMode != ServerpodRunMode.test &&
      pod.config.role.name != 'maintenance') {
    await pod.withSession((session) async {
      await AuthBootstrap.seedDemoAccounts(session);
    });

    if (pod.config.futureCall.enabled &&
        pod.config.futureCallExecutionEnabled) {
      stdout.writeln(
        '[Alerty] Scheduling recurring FutureCall '
        '(${HazardIngestFutureCall.jobIdentifier}) every '
        '${HazardIngestFutureCall.ingestInterval.inMinutes}m.',
      );
      await pod.futureCalls.cancel(HazardIngestFutureCall.jobIdentifier);
      await pod.futureCalls
          .callRecurring(identifier: HazardIngestFutureCall.jobIdentifier)
          .every(
            HazardIngestFutureCall.ingestInterval,
            start: DateTime.now().toUtc(),
          )
          .hazardIngest
          .ingest();
    } else {
      // Serverpod Cloud Starter disables FutureCall execution when scaling to zero;
      // run an in-process timer fallback so ingestion still runs automatically.
      stdout.writeln(
        '[Alerty] futureCallExecutionEnabled=false; starting in-process '
        'USGS ingestion every ${HazardIngestFutureCall.ingestInterval.inMinutes}m.',
      );
      unawaited(_runFallbackIngest(pod));
      final timer = Timer.periodic(
        HazardIngestFutureCall.ingestInterval,
        (_) => unawaited(_runFallbackIngest(pod)),
      );
      pod.experimental.shutdownTasks.addTask(
        'usgs-fallback-timer',
        () async => timer.cancel(),
      );
    }
  }
}

Future<void> _runFallbackIngest(Serverpod pod) async {
  try {
    await pod.withSession((session) async {
      await HazardIngestService().ingestFromUsgs(session);
    });
  } catch (e, stackTrace) {
    stderr.writeln('[Alerty] Fallback USGS ingestion failed: $e\n$stackTrace');
  }
}

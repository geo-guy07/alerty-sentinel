import 'dart:async';

import 'package:hello_serverpod_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Subscription, Alert, and Admin endpoints', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();

    late UuidValue regularUserId;
    late UuidValue adminUserId;

    setUp(() async {
      const authUsers = AuthUsers();
      final regularUser = await authUsers.create(session);
      final adminUser = await authUsers.create(
        session,
        scopes: {Scope.admin},
      );
      regularUserId = regularUser.id;
      adminUserId = adminUser.id;
    });

    test(
      'when unauthenticated then protected endpoints reject access',
      () async {
        final unauthed = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.unauthenticated(),
        );

        await expectLater(
          endpoints.subscription.mySubscription(unauthed),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
        await expectLater(
          endpoints.alert.myAlerts(unauthed),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
        await expectLater(
          endpoints.admin.simulateEarthquake(unauthed, 26.2, 78.2, 5.0),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      },
    );

    test(
      'when non-admin simulates earthquake then throws insufficient access',
      () async {
        final regularAuthed = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            regularUserId.toString(),
            {},
          ),
        );

        await expectLater(
          endpoints.admin.simulateEarthquake(regularAuthed, 26.2, 78.2, 5.0),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
      },
    );

    test(
      'when user subscribes and admin simulates nearby earthquake then persists alert and streams live',
      () async {
        final regularAuthed = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            regularUserId.toString(),
            {},
          ),
        );
        final adminAuthed = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            adminUserId.toString(),
            {Scope.admin},
          ),
        );

        final sub = await endpoints.subscription.subscribe(
          regularAuthed,
          26.2183,
          78.1828,
          120.0,
          3.0,
        );
        expect(sub.isActive, isTrue);
        expect(sub.radiusKm, 120.0);

        final fetchedSub = await endpoints.subscription.mySubscription(
          regularAuthed,
        );
        expect(fetchedSub?.id, sub.id);

        // Start listening on live alert stream before simulation.
        final alertStream = endpoints.alert.watchAlerts(regularAuthed);
        final firstAlertCompleter = Completer<Alert>();
        final streamSub = alertStream.listen(
          (a) {
            if (!firstAlertCompleter.isCompleted) {
              firstAlertCompleter.complete(a);
            }
          },
          onError: (Object e, StackTrace st) {
            if (!firstAlertCompleter.isCompleted) {
              firstAlertCompleter.completeError(e, st);
            }
          },
        );
        await flushEventQueue();
        await Future<void>.delayed(const Duration(milliseconds: 100));

        // Below-threshold event should NOT trigger an alert.
        await endpoints.admin.simulateEarthquake(
          adminAuthed,
          26.22,
          78.19,
          2.1,
          place: 'Minor tremor',
        );

        // Above-threshold nearby event SHOULD persist and stream an alert.
        final simulated = await endpoints.admin.simulateEarthquake(
          adminAuthed,
          26.25,
          78.20,
          5.6,
          place: 'Gwalior Demo Fault',
        );
        expect(simulated.source, 'simulation');

        final liveAlert = await firstAlertCompleter.future.timeout(
          const Duration(seconds: 5),
        );
        await streamSub.cancel();
        expect(liveAlert.hazardEventId, simulated.id);
        expect(liveAlert.magnitude, 5.6);
        expect(liveAlert.hazardEvent?.place, 'Gwalior Demo Fault');

        final alerts = await endpoints.alert.myAlerts(regularAuthed);
        expect(alerts, hasLength(1));
        expect(alerts.single.isRead, isFalse);

        final marked = await endpoints.alert.markAsRead(
          regularAuthed,
          alerts.single.id!,
        );
        expect(marked, isTrue);

        final updatedAlerts = await endpoints.alert.myAlerts(regularAuthed);
        expect(updatedAlerts.single.isRead, isTrue);

        final unsubOk = await endpoints.subscription.unsubscribe(regularAuthed);
        expect(unsubOk, isTrue);
        expect(
          await endpoints.subscription.mySubscription(regularAuthed),
          isNull,
        );
      },
    );
  });
}

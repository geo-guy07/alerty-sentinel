import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

/// Seeds idempotent demo user and admin accounts so judges and demos can sign in
/// immediately alongside standard email registration.
class AuthBootstrap {
  static const demoAdminEmail = 'admin@alerty.app';
  static const demoUserEmail = 'user@alerty.app';

  /// Ensures demo admin (with `Scope.admin`) and demo user accounts exist.
  static Future<void> seedDemoAccounts(
    Session session, {
    String? adminPassword,
    String? userPassword,
  }) async {
    final resolvedAdminPassword =
        adminPassword ??
        session.passwords['demoAdminPassword'] ??
        'AlertyAdmin2026!';
    final resolvedUserPassword =
        userPassword ??
        session.passwords['demoUserPassword'] ??
        'AlertyUser2026!';

    await _ensureAccount(
      session,
      email: demoAdminEmail,
      password: resolvedAdminPassword,
      fullName: 'Alerty Admin',
      scopes: {Scope.admin},
    );
    await _ensureAccount(
      session,
      email: demoUserEmail,
      password: resolvedUserPassword,
      fullName: 'Alerty Demo User',
      scopes: const {},
    );
  }

  static Future<void> _ensureAccount(
    Session session, {
    required String email,
    required String password,
    required String fullName,
    required Set<Scope> scopes,
  }) async {
    final emailAdmin = AuthServices.instance.emailIdp.admin;
    final existing = await emailAdmin.findAccount(session, email: email);
    if (existing != null) {
      if (scopes.isNotEmpty) {
        final authUser = await AuthServices.instance.authUsers.get(
          session,
          authUserId: existing.authUserId,
        );
        if (!authUser.scopes.containsAll(scopes)) {
          await AuthServices.instance.authUsers.update(
            session,
            authUserId: existing.authUserId,
            scopes: {...authUser.scopes, ...scopes},
          );
        }
      }
      return;
    }

    final authUser = await AuthServices.instance.authUsers.create(
      session,
      scopes: scopes,
    );
    await AuthServices.instance.userProfiles.createUserProfile(
      session,
      authUser.id,
      UserProfileData(email: email, fullName: fullName),
    );
    await emailAdmin.createEmailAuthentication(
      session,
      authUserId: authUser.id,
      email: email,
      password: password,
    );

    final msg =
        'Seeded demo auth account: $email (scopes: ${scopes.map((s) => s.name).join(",")})';
    session.log(msg);
    stdout.writeln('[Alerty] $msg');
  }
}

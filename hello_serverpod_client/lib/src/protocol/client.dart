/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;
import 'package:hello_serverpod_client/src/protocol/alerts/alert.dart'
    as _i9ni29zb;
import 'package:hello_serverpod_client/src/protocol/hazards/hazard_event.dart'
    as _irj3dqbj;
import 'package:hello_serverpod_client/src/protocol/hazards/risk_result.dart'
    as _i7r0b1mn;
import 'package:hello_serverpod_client/src/protocol/ideas/idea.dart'
    as _iygbz4re;
import 'package:hello_serverpod_client/src/protocol/subscriptions/subscription.dart'
    as _iuh8exgx;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Admin-only endpoint for simulating hazard events during demos and testing.
/// {@category Endpoint}
class EndpointAdmin extends _isc.EndpointRef {
  EndpointAdmin(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'admin';

  /// Inserts a simulated earthquake [HazardEvent], invalidates nearby caches,
  /// and runs the live [AlertPipelineService] to notify matching subscribers.
  _ida.Future<_irj3dqbj.HazardEvent> simulateEarthquake(
    double lat,
    double lng,
    double magnitude, {
    String? place,
  }) => caller.callServerEndpoint<_irj3dqbj.HazardEvent>(
    'admin',
    'simulateEarthquake',
    {
      'lat': lat,
      'lng': lng,
      'magnitude': magnitude,
      'place': place,
    },
  );
}

/// Authenticated endpoint for reading alert history and streaming live alerts.
/// {@category Endpoint}
class EndpointAlert extends _isc.EndpointRef {
  EndpointAlert(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'alert';

  /// Returns the signed-in user's alerts ordered newest first.
  _ida.Future<List<_i9ni29zb.Alert>> myAlerts({int? limit}) =>
      caller.callServerEndpoint<List<_i9ni29zb.Alert>>(
        'alert',
        'myAlerts',
        {'limit': limit},
      );

  /// Marks an alert belonging to the signed-in user as read.
  _ida.Future<bool> markAsRead(int alertId) => caller.callServerEndpoint<bool>(
    'alert',
    'markAsRead',
    {'alertId': alertId},
  );

  /// Streams live [Alert] objects pushed to the signed-in user in real time.
  _ida.Stream<_i9ni29zb.Alert> watchAlerts() =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_i9ni29zb.Alert>,
        _i9ni29zb.Alert
      >(
        'alert',
        'watchAlerts',
        {},
        {},
      );
}

/// Exposes Serverpod's email/password registration, login, and password reset endpoints.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// Exposes Serverpod's JWT access-token refresh endpoint.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Exposes read-only and editable profile endpoints for signed-in users.
/// {@category Endpoint}
class EndpointUserProfile extends _iacc.EndpointUserProfileEditBase {
  EndpointUserProfile(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'userProfile';

  /// Removes the user's uploaded image, setting it to null.
  ///
  /// The client should handle displaying a placeholder for users without images.
  @override
  _ida.Future<_iacc.UserProfileModel> removeUserImage() =>
      caller.callServerEndpoint<_iacc.UserProfileModel>(
        'userProfile',
        'removeUserImage',
        {},
      );

  /// Sets a new user image for the signed in user.
  @override
  _ida.Future<_iacc.UserProfileModel> setUserImage(_idt.ByteData image) =>
      caller.callServerEndpoint<_iacc.UserProfileModel>(
        'userProfile',
        'setUserImage',
        {'image': image},
      );

  /// Changes the name of a user.
  @override
  _ida.Future<_iacc.UserProfileModel> changeUserName(String? userName) =>
      caller.callServerEndpoint<_iacc.UserProfileModel>(
        'userProfile',
        'changeUserName',
        {'userName': userName},
      );

  /// Changes the full name of a user.
  @override
  _ida.Future<_iacc.UserProfileModel> changeFullName(String? fullName) =>
      caller.callServerEndpoint<_iacc.UserProfileModel>(
        'userProfile',
        'changeFullName',
        {'fullName': fullName},
      );

  /// Returns the user profile of the current user.
  @override
  _ida.Future<_iacc.UserProfileModel> get() =>
      caller.callServerEndpoint<_iacc.UserProfileModel>(
        'userProfile',
        'get',
        {},
      );
}

/// Public endpoint for querying nearby hazard events and risk scores.
/// {@category Endpoint}
class EndpointHazard extends _isc.EndpointRef {
  EndpointHazard(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'hazard';

  /// Returns recent hazard events within [radiusKm] of ([lat], [lng])
  /// from the last [hours] hours, sorted newest first.
  ///
  /// Results are cached briefly in [Session.caches.local] keyed by rounded
  /// coordinates, radius, and lookback window.
  _ida.Future<List<_irj3dqbj.HazardEvent>> getNearbyEvents(
    double lat,
    double lng,
    double radiusKm,
    int hours,
  ) => caller.callServerEndpoint<List<_irj3dqbj.HazardEvent>>(
    'hazard',
    'getNearbyEvents',
    {
      'lat': lat,
      'lng': lng,
      'radiusKm': radiusKm,
      'hours': hours,
    },
  );

  /// Computes a 0-100 hyperlocal [RiskResult] combining recent nearby
  /// earthquakes and cached Open-Meteo heat conditions.
  _ida.Future<_i7r0b1mn.RiskResult> getRiskScore(
    double lat,
    double lng,
  ) => caller.callServerEndpoint<_i7r0b1mn.RiskResult>(
    'hazard',
    'getRiskScore',
    {
      'lat': lat,
      'lng': lng,
    },
  );
}

/// A small database-backed API for collecting and discovering project ideas.
/// {@category Endpoint}
class EndpointIdea extends _isc.EndpointRef {
  EndpointIdea(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'idea';

  /// Stores an idea and returns the saved database row.
  _ida.Future<_iygbz4re.Idea> create(
    String title,
    String category,
  ) => caller.callServerEndpoint<_iygbz4re.Idea>(
    'idea',
    'create',
    {
      'title': title,
      'category': category,
    },
  );

  /// Lists the most recently created ideas.
  _ida.Future<List<_iygbz4re.Idea>> list() =>
      caller.callServerEndpoint<List<_iygbz4re.Idea>>(
        'idea',
        'list',
        {},
      );

  /// Returns a saved idea, creating a seed idea on an empty database.
  _ida.Future<_iygbz4re.Idea> random() =>
      caller.callServerEndpoint<_iygbz4re.Idea>(
        'idea',
        'random',
        {},
      );
}

/// Authenticated endpoint for managing a user's hazard alert subscription.
/// {@category Endpoint}
class EndpointSubscription extends _isc.EndpointRef {
  EndpointSubscription(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'subscription';

  /// Creates or updates the signed-in user's hazard monitoring subscription.
  _ida.Future<_iuh8exgx.Subscription> subscribe(
    double lat,
    double lng,
    double radiusKm,
    double minMagnitude,
  ) => caller.callServerEndpoint<_iuh8exgx.Subscription>(
    'subscription',
    'subscribe',
    {
      'lat': lat,
      'lng': lng,
      'radiusKm': radiusKm,
      'minMagnitude': minMagnitude,
    },
  );

  /// Deactivates the signed-in user's hazard monitoring subscription.
  _ida.Future<bool> unsubscribe() => caller.callServerEndpoint<bool>(
    'subscription',
    'unsubscribe',
    {},
  );

  /// Returns the signed-in user's active subscription, or `null` if none.
  _ida.Future<_iuh8exgx.Subscription?> mySubscription() =>
      caller.callServerEndpoint<_iuh8exgx.Subscription?>(
        'subscription',
        'mySubscription',
        {},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointAdmin admin = EndpointAdmin(this);

  late final EndpointAlert alert = EndpointAlert(this);

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointUserProfile userProfile = EndpointUserProfile(this);

  late final EndpointHazard hazard = EndpointHazard(this);

  late final EndpointIdea idea = EndpointIdea(this);

  late final EndpointSubscription subscription = EndpointSubscription(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'admin': admin,
    'alert': alert,
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'userProfile': userProfile,
    'hazard': hazard,
    'idea': idea,
    'subscription': subscription,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}

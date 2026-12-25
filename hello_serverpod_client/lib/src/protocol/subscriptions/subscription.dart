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
import 'package:hello_serverpod_client/src/protocol/protocol.dart' as _irfvbxxn;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class Subscription
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Subscription._({
    this.id,
    required this.authUserId,
    this.authUser,
    required this.latitude,
    required this.longitude,
    double? radiusKm,
    double? minMagnitude,
    bool? isActive,
    DateTime? updatedAt,
  }) : radiusKm = radiusKm ?? 100.0,
       minMagnitude = minMagnitude ?? 2.5,
       isActive = isActive ?? true,
       updatedAt = updatedAt ?? DateTime.now();

  factory Subscription({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    required double latitude,
    required double longitude,
    double? radiusKm,
    double? minMagnitude,
    bool? isActive,
    DateTime? updatedAt,
  }) = _SubscriptionImpl;

  factory Subscription.fromJson(Map<String, dynamic> jsonSerialization) {
    return Subscription(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _irfvbxxn.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['authUser'],
            ),
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      radiusKm: (jsonSerialization['radiusKm'] as num?)?.toDouble(),
      minMagnitude: (jsonSerialization['minMagnitude'] as num?)?.toDouble(),
      isActive: jsonSerialization['isActive'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  _iacc.AuthUser? authUser;

  double latitude;

  double longitude;

  double radiusKm;

  double minMagnitude;

  bool isActive;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Subscription]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Subscription copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedSubscription$authUser(),
    double? latitude,
    double? longitude,
    double? radiusKm,
    double? minMagnitude,
    bool? isActive,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Subscription',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'radiusKm': radiusKm,
      'minMagnitude': minMagnitude,
      'isActive': isActive,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Subscription',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      'latitude': latitude,
      'longitude': longitude,
      'radiusKm': radiusKm,
      'minMagnitude': minMagnitude,
      'isActive': isActive,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedSubscription$authUser extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedSubscription$authUser();
}

class _SubscriptionImpl extends Subscription {
  _SubscriptionImpl({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    required double latitude,
    required double longitude,
    double? radiusKm,
    double? minMagnitude,
    bool? isActive,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         authUser: authUser,
         latitude: latitude,
         longitude: longitude,
         radiusKm: radiusKm,
         minMagnitude: minMagnitude,
         isActive: isActive,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Subscription]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Subscription copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedSubscription$authUser(),
    double? latitude,
    double? longitude,
    double? radiusKm,
    double? minMagnitude,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return Subscription(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      authUser: authUser is _isc.UndefinedSentinel
          ? this.authUser?.copyWith()
          : authUser,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusKm: radiusKm ?? this.radiusKm,
      minMagnitude: minMagnitude ?? this.minMagnitude,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

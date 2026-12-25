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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../hazards/hazard_event.dart' as _iw7soljd;
import '../subscriptions/subscription.dart' as _ib8hd1dj;

abstract class Alert
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Alert._({
    this.id,
    required this.hazardEventId,
    this.hazardEvent,
    required this.subscriptionId,
    this.subscription,
    required this.authUserId,
    required this.title,
    required this.message,
    required this.distanceKm,
    required this.magnitude,
    bool? isRead,
    DateTime? createdAt,
  }) : isRead = isRead ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory Alert({
    int? id,
    required int hazardEventId,
    _iw7soljd.HazardEvent? hazardEvent,
    required int subscriptionId,
    _ib8hd1dj.Subscription? subscription,
    required _isc.UuidValue authUserId,
    required String title,
    required String message,
    required double distanceKm,
    required double magnitude,
    bool? isRead,
    DateTime? createdAt,
  }) = _AlertImpl;

  factory Alert.fromJson(Map<String, dynamic> jsonSerialization) {
    return Alert(
      id: jsonSerialization['id'] as int?,
      hazardEventId: jsonSerialization['hazardEventId'] as int,
      hazardEvent: jsonSerialization['hazardEvent'] == null
          ? null
          : _irfvbxxn.Protocol().deserialize<_iw7soljd.HazardEvent>(
              jsonSerialization['hazardEvent'],
            ),
      subscriptionId: jsonSerialization['subscriptionId'] as int,
      subscription: jsonSerialization['subscription'] == null
          ? null
          : _irfvbxxn.Protocol().deserialize<_ib8hd1dj.Subscription>(
              jsonSerialization['subscription'],
            ),
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      title: jsonSerialization['title'] as String,
      message: jsonSerialization['message'] as String,
      distanceKm: (jsonSerialization['distanceKm'] as num).toDouble(),
      magnitude: (jsonSerialization['magnitude'] as num).toDouble(),
      isRead: jsonSerialization['isRead'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isRead']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int hazardEventId;

  _iw7soljd.HazardEvent? hazardEvent;

  int subscriptionId;

  _ib8hd1dj.Subscription? subscription;

  _isc.UuidValue authUserId;

  String title;

  String message;

  double distanceKm;

  double magnitude;

  bool isRead;

  DateTime createdAt;

  /// Returns a shallow copy of this [Alert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Alert copyWith({
    int? id,
    int? hazardEventId,
    _iw7soljd.HazardEvent? hazardEvent = const _UndefinedAlert$hazardEvent(),
    int? subscriptionId,
    _ib8hd1dj.Subscription? subscription = const _UndefinedAlert$subscription(),
    _isc.UuidValue? authUserId,
    String? title,
    String? message,
    double? distanceKm,
    double? magnitude,
    bool? isRead,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Alert',
      if (id != null) 'id': id,
      'hazardEventId': hazardEventId,
      if (hazardEvent != null) 'hazardEvent': hazardEvent?.toJson(),
      'subscriptionId': subscriptionId,
      if (subscription != null) 'subscription': subscription?.toJson(),
      'authUserId': authUserId.toJson(),
      'title': title,
      'message': message,
      'distanceKm': distanceKm,
      'magnitude': magnitude,
      'isRead': isRead,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Alert',
      if (id != null) 'id': id,
      'hazardEventId': hazardEventId,
      if (hazardEvent != null) 'hazardEvent': hazardEvent?.toJsonForProtocol(),
      'subscriptionId': subscriptionId,
      if (subscription != null)
        'subscription': subscription?.toJsonForProtocol(),
      'authUserId': authUserId.toJson(),
      'title': title,
      'message': message,
      'distanceKm': distanceKm,
      'magnitude': magnitude,
      'isRead': isRead,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedAlert$hazardEvent extends _isc.UndefinedSentinel
    implements _iw7soljd.HazardEvent {
  const _UndefinedAlert$hazardEvent();
}

class _UndefinedAlert$subscription extends _isc.UndefinedSentinel
    implements _ib8hd1dj.Subscription {
  const _UndefinedAlert$subscription();
}

class _AlertImpl extends Alert {
  _AlertImpl({
    int? id,
    required int hazardEventId,
    _iw7soljd.HazardEvent? hazardEvent,
    required int subscriptionId,
    _ib8hd1dj.Subscription? subscription,
    required _isc.UuidValue authUserId,
    required String title,
    required String message,
    required double distanceKm,
    required double magnitude,
    bool? isRead,
    DateTime? createdAt,
  }) : super._(
         id: id,
         hazardEventId: hazardEventId,
         hazardEvent: hazardEvent,
         subscriptionId: subscriptionId,
         subscription: subscription,
         authUserId: authUserId,
         title: title,
         message: message,
         distanceKm: distanceKm,
         magnitude: magnitude,
         isRead: isRead,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Alert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Alert copyWith({
    Object? id = _Undefined,
    int? hazardEventId,
    _iw7soljd.HazardEvent? hazardEvent = const _UndefinedAlert$hazardEvent(),
    int? subscriptionId,
    _ib8hd1dj.Subscription? subscription = const _UndefinedAlert$subscription(),
    _isc.UuidValue? authUserId,
    String? title,
    String? message,
    double? distanceKm,
    double? magnitude,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return Alert(
      id: id is int? ? id : this.id,
      hazardEventId: hazardEventId ?? this.hazardEventId,
      hazardEvent: hazardEvent is _isc.UndefinedSentinel
          ? this.hazardEvent?.copyWith()
          : hazardEvent,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      subscription: subscription is _isc.UndefinedSentinel
          ? this.subscription?.copyWith()
          : subscription,
      authUserId: authUserId ?? this.authUserId,
      title: title ?? this.title,
      message: message ?? this.message,
      distanceKm: distanceKm ?? this.distanceKm,
      magnitude: magnitude ?? this.magnitude,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class HazardEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  HazardEvent._({
    this.id,
    required this.externalId,
    required this.hazardType,
    required this.title,
    required this.place,
    required this.magnitude,
    required this.latitude,
    required this.longitude,
    this.depthKm,
    required this.occurredAt,
    required this.source,
    this.url,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory HazardEvent({
    int? id,
    required String externalId,
    required String hazardType,
    required String title,
    required String place,
    required double magnitude,
    required double latitude,
    required double longitude,
    double? depthKm,
    required DateTime occurredAt,
    required String source,
    String? url,
    DateTime? createdAt,
  }) = _HazardEventImpl;

  factory HazardEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return HazardEvent(
      id: jsonSerialization['id'] as int?,
      externalId: jsonSerialization['externalId'] as String,
      hazardType: jsonSerialization['hazardType'] as String,
      title: jsonSerialization['title'] as String,
      place: jsonSerialization['place'] as String,
      magnitude: (jsonSerialization['magnitude'] as num).toDouble(),
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      depthKm: (jsonSerialization['depthKm'] as num?)?.toDouble(),
      occurredAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['occurredAt'],
      ),
      source: jsonSerialization['source'] as String,
      url: jsonSerialization['url'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String externalId;

  String hazardType;

  String title;

  String place;

  double magnitude;

  double latitude;

  double longitude;

  double? depthKm;

  DateTime occurredAt;

  String source;

  String? url;

  DateTime createdAt;

  /// Returns a shallow copy of this [HazardEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HazardEvent copyWith({
    int? id,
    String? externalId,
    String? hazardType,
    String? title,
    String? place,
    double? magnitude,
    double? latitude,
    double? longitude,
    double? depthKm,
    DateTime? occurredAt,
    String? source,
    String? url,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HazardEvent',
      if (id != null) 'id': id,
      'externalId': externalId,
      'hazardType': hazardType,
      'title': title,
      'place': place,
      'magnitude': magnitude,
      'latitude': latitude,
      'longitude': longitude,
      if (depthKm != null) 'depthKm': depthKm,
      'occurredAt': occurredAt.toJson(),
      'source': source,
      if (url != null) 'url': url,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HazardEvent',
      if (id != null) 'id': id,
      'externalId': externalId,
      'hazardType': hazardType,
      'title': title,
      'place': place,
      'magnitude': magnitude,
      'latitude': latitude,
      'longitude': longitude,
      if (depthKm != null) 'depthKm': depthKm,
      'occurredAt': occurredAt.toJson(),
      'source': source,
      if (url != null) 'url': url,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HazardEventImpl extends HazardEvent {
  _HazardEventImpl({
    int? id,
    required String externalId,
    required String hazardType,
    required String title,
    required String place,
    required double magnitude,
    required double latitude,
    required double longitude,
    double? depthKm,
    required DateTime occurredAt,
    required String source,
    String? url,
    DateTime? createdAt,
  }) : super._(
         id: id,
         externalId: externalId,
         hazardType: hazardType,
         title: title,
         place: place,
         magnitude: magnitude,
         latitude: latitude,
         longitude: longitude,
         depthKm: depthKm,
         occurredAt: occurredAt,
         source: source,
         url: url,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [HazardEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HazardEvent copyWith({
    Object? id = _Undefined,
    String? externalId,
    String? hazardType,
    String? title,
    String? place,
    double? magnitude,
    double? latitude,
    double? longitude,
    Object? depthKm = _Undefined,
    DateTime? occurredAt,
    String? source,
    Object? url = _Undefined,
    DateTime? createdAt,
  }) {
    return HazardEvent(
      id: id is int? ? id : this.id,
      externalId: externalId ?? this.externalId,
      hazardType: hazardType ?? this.hazardType,
      title: title ?? this.title,
      place: place ?? this.place,
      magnitude: magnitude ?? this.magnitude,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      depthKm: depthKm is double? ? depthKm : this.depthKm,
      occurredAt: occurredAt ?? this.occurredAt,
      source: source ?? this.source,
      url: url is String? ? url : this.url,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

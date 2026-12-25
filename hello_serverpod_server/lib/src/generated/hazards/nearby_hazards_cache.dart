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
import 'package:hello_serverpod_server/src/generated/protocol.dart'
    as _ihk6okpt;
import 'package:serverpod/serverpod.dart' as _is;
import '../hazards/hazard_event.dart' as _iw7soljd;

abstract class NearbyHazardsCache
    implements _is.SerializableModel, _is.ProtocolSerialization {
  NearbyHazardsCache._({required this.events});

  factory NearbyHazardsCache({required List<_iw7soljd.HazardEvent> events}) =
      _NearbyHazardsCacheImpl;

  factory NearbyHazardsCache.fromJson(Map<String, dynamic> jsonSerialization) {
    return NearbyHazardsCache(
      events: _ihk6okpt.Protocol().deserialize<List<_iw7soljd.HazardEvent>>(
        jsonSerialization['events'],
      ),
    );
  }

  List<_iw7soljd.HazardEvent> events;

  /// Returns a shallow copy of this [NearbyHazardsCache]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  NearbyHazardsCache copyWith({List<_iw7soljd.HazardEvent>? events});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NearbyHazardsCache',
      'events': events.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _NearbyHazardsCacheImpl extends NearbyHazardsCache {
  _NearbyHazardsCacheImpl({required List<_iw7soljd.HazardEvent> events})
    : super._(events: events);

  /// Returns a shallow copy of this [NearbyHazardsCache]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  NearbyHazardsCache copyWith({List<_iw7soljd.HazardEvent>? events}) {
    return NearbyHazardsCache(
      events: events ?? this.events.map((e0) => e0.copyWith()).toList(),
    );
  }
}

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
import 'package:serverpod/serverpod.dart' as _is;

abstract class WeatherSnapshot
    implements _is.SerializableModel, _is.ProtocolSerialization {
  WeatherSnapshot._({
    required this.temperatureC,
    required this.apparentTemperatureC,
    required this.fetchedAt,
  });

  factory WeatherSnapshot({
    required double temperatureC,
    required double apparentTemperatureC,
    required DateTime fetchedAt,
  }) = _WeatherSnapshotImpl;

  factory WeatherSnapshot.fromJson(Map<String, dynamic> jsonSerialization) {
    return WeatherSnapshot(
      temperatureC: (jsonSerialization['temperatureC'] as num).toDouble(),
      apparentTemperatureC: (jsonSerialization['apparentTemperatureC'] as num)
          .toDouble(),
      fetchedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['fetchedAt'],
      ),
    );
  }

  double temperatureC;

  double apparentTemperatureC;

  DateTime fetchedAt;

  /// Returns a shallow copy of this [WeatherSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  WeatherSnapshot copyWith({
    double? temperatureC,
    double? apparentTemperatureC,
    DateTime? fetchedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WeatherSnapshot',
      'temperatureC': temperatureC,
      'apparentTemperatureC': apparentTemperatureC,
      'fetchedAt': fetchedAt.toJson(),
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

class _WeatherSnapshotImpl extends WeatherSnapshot {
  _WeatherSnapshotImpl({
    required double temperatureC,
    required double apparentTemperatureC,
    required DateTime fetchedAt,
  }) : super._(
         temperatureC: temperatureC,
         apparentTemperatureC: apparentTemperatureC,
         fetchedAt: fetchedAt,
       );

  /// Returns a shallow copy of this [WeatherSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  WeatherSnapshot copyWith({
    double? temperatureC,
    double? apparentTemperatureC,
    DateTime? fetchedAt,
  }) {
    return WeatherSnapshot(
      temperatureC: temperatureC ?? this.temperatureC,
      apparentTemperatureC: apparentTemperatureC ?? this.apparentTemperatureC,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }
}

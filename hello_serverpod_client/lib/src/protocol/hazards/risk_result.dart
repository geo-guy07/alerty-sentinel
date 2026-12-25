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

abstract class RiskResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RiskResult._({
    required this.score,
    required this.level,
    required this.advice,
    required this.earthquakeScore,
    required this.heatScore,
    required this.nearbyEventCount,
    this.maxMagnitude,
    this.temperatureC,
    this.apparentTemperatureC,
    required this.computedAt,
  });

  factory RiskResult({
    required int score,
    required String level,
    required String advice,
    required int earthquakeScore,
    required int heatScore,
    required int nearbyEventCount,
    double? maxMagnitude,
    double? temperatureC,
    double? apparentTemperatureC,
    required DateTime computedAt,
  }) = _RiskResultImpl;

  factory RiskResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return RiskResult(
      score: jsonSerialization['score'] as int,
      level: jsonSerialization['level'] as String,
      advice: jsonSerialization['advice'] as String,
      earthquakeScore: jsonSerialization['earthquakeScore'] as int,
      heatScore: jsonSerialization['heatScore'] as int,
      nearbyEventCount: jsonSerialization['nearbyEventCount'] as int,
      maxMagnitude: (jsonSerialization['maxMagnitude'] as num?)?.toDouble(),
      temperatureC: (jsonSerialization['temperatureC'] as num?)?.toDouble(),
      apparentTemperatureC: (jsonSerialization['apparentTemperatureC'] as num?)
          ?.toDouble(),
      computedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['computedAt'],
      ),
    );
  }

  int score;

  String level;

  String advice;

  int earthquakeScore;

  int heatScore;

  int nearbyEventCount;

  double? maxMagnitude;

  double? temperatureC;

  double? apparentTemperatureC;

  DateTime computedAt;

  /// Returns a shallow copy of this [RiskResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RiskResult copyWith({
    int? score,
    String? level,
    String? advice,
    int? earthquakeScore,
    int? heatScore,
    int? nearbyEventCount,
    double? maxMagnitude,
    double? temperatureC,
    double? apparentTemperatureC,
    DateTime? computedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RiskResult',
      'score': score,
      'level': level,
      'advice': advice,
      'earthquakeScore': earthquakeScore,
      'heatScore': heatScore,
      'nearbyEventCount': nearbyEventCount,
      if (maxMagnitude != null) 'maxMagnitude': maxMagnitude,
      if (temperatureC != null) 'temperatureC': temperatureC,
      if (apparentTemperatureC != null)
        'apparentTemperatureC': apparentTemperatureC,
      'computedAt': computedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RiskResult',
      'score': score,
      'level': level,
      'advice': advice,
      'earthquakeScore': earthquakeScore,
      'heatScore': heatScore,
      'nearbyEventCount': nearbyEventCount,
      if (maxMagnitude != null) 'maxMagnitude': maxMagnitude,
      if (temperatureC != null) 'temperatureC': temperatureC,
      if (apparentTemperatureC != null)
        'apparentTemperatureC': apparentTemperatureC,
      'computedAt': computedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RiskResultImpl extends RiskResult {
  _RiskResultImpl({
    required int score,
    required String level,
    required String advice,
    required int earthquakeScore,
    required int heatScore,
    required int nearbyEventCount,
    double? maxMagnitude,
    double? temperatureC,
    double? apparentTemperatureC,
    required DateTime computedAt,
  }) : super._(
         score: score,
         level: level,
         advice: advice,
         earthquakeScore: earthquakeScore,
         heatScore: heatScore,
         nearbyEventCount: nearbyEventCount,
         maxMagnitude: maxMagnitude,
         temperatureC: temperatureC,
         apparentTemperatureC: apparentTemperatureC,
         computedAt: computedAt,
       );

  /// Returns a shallow copy of this [RiskResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RiskResult copyWith({
    int? score,
    String? level,
    String? advice,
    int? earthquakeScore,
    int? heatScore,
    int? nearbyEventCount,
    Object? maxMagnitude = _Undefined,
    Object? temperatureC = _Undefined,
    Object? apparentTemperatureC = _Undefined,
    DateTime? computedAt,
  }) {
    return RiskResult(
      score: score ?? this.score,
      level: level ?? this.level,
      advice: advice ?? this.advice,
      earthquakeScore: earthquakeScore ?? this.earthquakeScore,
      heatScore: heatScore ?? this.heatScore,
      nearbyEventCount: nearbyEventCount ?? this.nearbyEventCount,
      maxMagnitude: maxMagnitude is double? ? maxMagnitude : this.maxMagnitude,
      temperatureC: temperatureC is double? ? temperatureC : this.temperatureC,
      apparentTemperatureC: apparentTemperatureC is double?
          ? apparentTemperatureC
          : this.apparentTemperatureC,
      computedAt: computedAt ?? this.computedAt,
    );
  }
}

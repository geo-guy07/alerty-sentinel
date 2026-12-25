/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:hello_serverpod_client/src/protocol/alerts/alert.dart'
    as _i9ni29zb;
import 'package:hello_serverpod_client/src/protocol/hazards/hazard_event.dart'
    as _irj3dqbj;
import 'package:hello_serverpod_client/src/protocol/ideas/idea.dart'
    as _iygbz4re;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'alerts/alert.dart' as _idr76sms;
import 'hazards/hazard_event.dart' as _i4e23qzy;
import 'hazards/risk_result.dart' as _ihp0eiy5;
import 'ideas/idea.dart' as _it64ixt2;
import 'subscriptions/subscription.dart' as _imbfo1ol;
export 'alerts/alert.dart';
export 'hazards/hazard_event.dart';
export 'hazards/risk_result.dart';
export 'ideas/idea.dart';
export 'subscriptions/subscription.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_idr76sms.Alert>,
          _isc.getType<_i4e23qzy.HazardEvent>,
          _isc.getType<_ihp0eiy5.RiskResult>,
          _isc.getType<_it64ixt2.Idea>,
          _isc.getType<_imbfo1ol.Subscription>,
          _isc.getType<_idr76sms.Alert?>,
          _isc.getType<_i4e23qzy.HazardEvent?>,
          _isc.getType<_ihp0eiy5.RiskResult?>,
          _isc.getType<_it64ixt2.Idea?>,
          _isc.getType<_imbfo1ol.Subscription?>,
          _isc.getType<List<_i9ni29zb.Alert>>,
          _isc.getType<List<_irj3dqbj.HazardEvent>>,
          _isc.getType<List<_iygbz4re.Idea>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Alert',
          'HazardEvent',
          'RiskResult',
          'Idea',
          'Subscription',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _idr76sms.Alert) {
      return _idr76sms.Alert.fromJson(data) as T;
    }
    if (t == _i4e23qzy.HazardEvent) {
      return _i4e23qzy.HazardEvent.fromJson(data) as T;
    }
    if (t == _ihp0eiy5.RiskResult) {
      return _ihp0eiy5.RiskResult.fromJson(data) as T;
    }
    if (t == _it64ixt2.Idea) {
      return _it64ixt2.Idea.fromJson(data) as T;
    }
    if (t == _imbfo1ol.Subscription) {
      return _imbfo1ol.Subscription.fromJson(data) as T;
    }
    if (t == _isc.getType<_idr76sms.Alert?>()) {
      return (data != null ? _idr76sms.Alert.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i4e23qzy.HazardEvent?>()) {
      return (data != null ? _i4e23qzy.HazardEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihp0eiy5.RiskResult?>()) {
      return (data != null ? _ihp0eiy5.RiskResult.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_it64ixt2.Idea?>()) {
      return (data != null ? _it64ixt2.Idea.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imbfo1ol.Subscription?>()) {
      return (data != null ? _imbfo1ol.Subscription.fromJson(data) : null) as T;
    }
    if (t == List<_i9ni29zb.Alert>) {
      return (data as List).map((e) => deserialize<_i9ni29zb.Alert>(e)).toList()
          as T;
    }
    if (t == List<_irj3dqbj.HazardEvent>) {
      return (data as List)
              .map((e) => deserialize<_irj3dqbj.HazardEvent>(e))
              .toList()
          as T;
    }
    if (t == List<_iygbz4re.Idea>) {
      return (data as List).map((e) => deserialize<_iygbz4re.Idea>(e)).toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _idr76sms.Alert => 'Alert',
      _i4e23qzy.HazardEvent => 'HazardEvent',
      _ihp0eiy5.RiskResult => 'RiskResult',
      _it64ixt2.Idea => 'Idea',
      _imbfo1ol.Subscription => 'Subscription',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'hello_serverpod.',
        '',
      );
    }

    switch (data) {
      case _idr76sms.Alert():
        return 'Alert';
      case _i4e23qzy.HazardEvent():
        return 'HazardEvent';
      case _ihp0eiy5.RiskResult():
        return 'RiskResult';
      case _it64ixt2.Idea():
        return 'Idea';
      case _imbfo1ol.Subscription():
        return 'Subscription';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Alert') {
      return deserialize<_idr76sms.Alert>(data['data']);
    }
    if (dataClassName == 'HazardEvent') {
      return deserialize<_i4e23qzy.HazardEvent>(data['data']);
    }
    if (dataClassName == 'RiskResult') {
      return deserialize<_ihp0eiy5.RiskResult>(data['data']);
    }
    if (dataClassName == 'Idea') {
      return deserialize<_it64ixt2.Idea>(data['data']);
    }
    if (dataClassName == 'Subscription') {
      return deserialize<_imbfo1ol.Subscription>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('hello_serverpod', this);
    _iacc.Protocol().registerHostProtocol('hello_serverpod', this);
  }

  @override
  String getModuleName() => 'hello_serverpod';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

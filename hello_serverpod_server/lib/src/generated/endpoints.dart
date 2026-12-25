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
import 'package:hello_serverpod_server/src/generated/future_calls.dart'
    as _i14fmroj;
import 'package:serverpod/serverpod.dart' as _is;
import '../hazards/hazard_endpoint.dart' as _i1pzvnzl;
import '../ideas/idea_endpoint.dart' as _i4cjlrah;
export 'future_calls.dart' show ServerpodFutureCallsGetter;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'hazard': _i1pzvnzl.HazardEndpoint()
        ..initialize(
          server,
          'hazard',
          null,
        ),
      'idea': _i4cjlrah.IdeaEndpoint()
        ..initialize(
          server,
          'idea',
          null,
        ),
    };
    connectors['hazard'] = _is.EndpointConnector(
      name: 'hazard',
      endpoint: endpoints['hazard']!,
      methodConnectors: {
        'getNearbyEvents': _is.MethodConnector(
          name: 'getNearbyEvents',
          params: {
            'lat': _is.ParameterDescription(
              name: 'lat',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'lng': _is.ParameterDescription(
              name: 'lng',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'radiusKm': _is.ParameterDescription(
              name: 'radiusKm',
              type: _is.getType<double>(),
              nullable: false,
            ),
            'hours': _is.ParameterDescription(
              name: 'hours',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hazard'] as _i1pzvnzl.HazardEndpoint)
                  .getNearbyEvents(
                    session,
                    params['lat'],
                    params['lng'],
                    params['radiusKm'],
                    params['hours'],
                  ),
        ),
      },
    );
    connectors['idea'] = _is.EndpointConnector(
      name: 'idea',
      endpoint: endpoints['idea']!,
      methodConnectors: {
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).create(
                session,
                params['title'],
                params['category'],
              ),
        ),
        'list': _is.MethodConnector(
          name: 'list',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).list(session),
        ),
        'random': _is.MethodConnector(
          name: 'random',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).random(session),
        ),
      },
    );
  }

  @override
  _is.FutureCallDispatch? get futureCalls {
    return _i14fmroj.FutureCalls();
  }
}

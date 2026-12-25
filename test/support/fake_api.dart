import 'package:mom_app/api.dart';

/// Stands in for the server. Nothing in the tests touches the network.
class FakeApi extends MomApi {
  FakeApi({Map<String, dynamic>? patient}) : patient = patient ?? {'id': 'p1', 'code': 'EH-1'};

  Map<String, dynamic> patient;

  /// Thrown by the next requests while set.
  Object? failure;

  /// Thrown by reads only: a change is saved, but loading it again fails.
  Object? readFailure;

  /// Completes before every answer, to look at the waiting state.
  Future<void>? gate;

  /// Every request as 'METHOD path', and the bodies that were sent.
  final calls = <String>[];
  final bodies = <Object?>[];

  @override
  Future<Map<String, dynamic>> request(String path, {String method = 'GET', Object? body}) async {
    calls.add('$method $path');
    if (method != 'GET') bodies.add(body);
    if (gate != null) await gate;
    if (failure != null) throw failure!;
    if (method == 'GET' && readFailure != null) throw readFailure!;
    if (path == '/api/auth/me') {
      return {
        'user': {'role': 'mom', 'patientId': 'p1'},
      };
    }
    if (path == '/api/auth/mom/login') {
      return {
        'token': 'new-token',
        'user': {'role': 'mom', 'patientId': 'p1'},
      };
    }
    if (method == 'PATCH' && RegExp(r'^/api/patients/[^/]+$').hasMatch(path)) {
      patient = {...patient, ...(body! as Map<String, dynamic>)};
    }
    if (method == 'PATCH' && path.contains('/visits/')) {
      final id = path.split('/').last;
      patient = {
        ...patient,
        'visits': [
          for (final v in patient['visits'] as List)
            if ((v as Map)['id'] == id) {...v, 'ack': true} else v,
        ],
      };
    }
    return {'patient': patient};
  }
}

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
import '../endpoints/quiz_endpoint.dart' as _i7z0uw2a;
import '../endpoints/room_endpoint.dart' as _io7erjyw;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'quiz': _i7z0uw2a.QuizEndpoint()
        ..initialize(
          server,
          'quiz',
          null,
        ),
      'room': _io7erjyw.RoomEndpoint()
        ..initialize(
          server,
          'room',
          null,
        ),
    };
    connectors['quiz'] = _is.EndpointConnector(
      name: 'quiz',
      endpoint: endpoints['quiz']!,
      methodConnectors: {
        'getAvailableGenres': _is.MethodConnector(
          name: 'getAvailableGenres',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint)
                  .getAvailableGenres(session),
        ),
        'selectGenre': _is.MethodConnector(
          name: 'selectGenre',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'genre': _is.ParameterDescription(
              name: 'genre',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'questionCount': _is.ParameterDescription(
              name: 'questionCount',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'timePerQuestionSeconds': _is.ParameterDescription(
              name: 'timePerQuestionSeconds',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint).selectGenre(
                    session,
                    params['roomId'],
                    params['hostToken'],
                    params['genre'],
                    questionCount: params['questionCount'],
                    timePerQuestionSeconds: params['timePerQuestionSeconds'],
                  ),
        ),
        'startQuiz': _is.MethodConnector(
          name: 'startQuiz',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint).startQuiz(
                    session,
                    params['roomId'],
                    params['hostToken'],
                  ),
        ),
        'nextQuestion': _is.MethodConnector(
          name: 'nextQuestion',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint).nextQuestion(
                    session,
                    params['roomId'],
                    params['hostToken'],
                  ),
        ),
        'endQuiz': _is.MethodConnector(
          name: 'endQuiz',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint).endQuiz(
                session,
                params['roomId'],
                params['hostToken'],
              ),
        ),
        'getActiveQuiz': _is.MethodConnector(
          name: 'getActiveQuiz',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint).getActiveQuiz(
                    session,
                    params['roomId'],
                  ),
        ),
        'getCurrentQuestion': _is.MethodConnector(
          name: 'getCurrentQuestion',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint)
                  .getCurrentQuestion(
                    session,
                    params['roomId'],
                  ),
        ),
      },
    );
    connectors['room'] = _is.EndpointConnector(
      name: 'room',
      endpoint: endpoints['room']!,
      methodConnectors: {
        'createRoom': _is.MethodConnector(
          name: 'createRoom',
          params: {
            'hostName': _is.ParameterDescription(
              name: 'hostName',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _io7erjyw.RoomEndpoint).createRoom(
                    session,
                    params['hostName'],
                  ),
        ),
        'joinRoom': _is.MethodConnector(
          name: 'joinRoom',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'playerName': _is.ParameterDescription(
              name: 'playerName',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _io7erjyw.RoomEndpoint).joinRoom(
                session,
                params['roomCode'],
                params['playerName'],
              ),
        ),
        'getRoomDetails': _is.MethodConnector(
          name: 'getRoomDetails',
          params: {
            'roomCode': _is.ParameterDescription(
              name: 'roomCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _io7erjyw.RoomEndpoint).getRoomDetails(
                    session,
                    params['roomCode'],
                  ),
        ),
        'getParticipants': _is.MethodConnector(
          name: 'getParticipants',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _io7erjyw.RoomEndpoint).getParticipants(
                    session,
                    params['roomId'],
                  ),
        ),
        'startRoom': _is.MethodConnector(
          name: 'startRoom',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _io7erjyw.RoomEndpoint).startRoom(
                    session,
                    params['roomId'],
                    params['hostToken'],
                  ),
        ),
        'endRoom': _is.MethodConnector(
          name: 'endRoom',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'hostToken': _is.ParameterDescription(
              name: 'hostToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _io7erjyw.RoomEndpoint).endRoom(
                session,
                params['roomId'],
                params['hostToken'],
              ),
        ),
        'leaveRoom': _is.MethodConnector(
          name: 'leaveRoom',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'participantId': _is.ParameterDescription(
              name: 'participantId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'sessionToken': _is.ParameterDescription(
              name: 'sessionToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['room'] as _io7erjyw.RoomEndpoint).leaveRoom(
                    session,
                    params['roomId'],
                    params['participantId'],
                    params['sessionToken'],
                  ),
        ),
        'watchRoom': _is.MethodStreamConnector(
          name: 'watchRoom',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['room'] as _io7erjyw.RoomEndpoint).watchRoom(
                session,
                params['roomId'],
              ),
        ),
      },
    );
  }
}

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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:live_quiz_arena_client/src/protocol/participant.dart'
    as _i3ey4dse;
import 'package:live_quiz_arena_client/src/protocol/room.dart' as _ixejo5lm;
import 'package:live_quiz_arena_client/src/protocol/room_event.dart'
    as _idoxnwsy;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Serverpod endpoint for room creation, joining, lifecycle, and lobby streaming.
/// {@category Endpoint}
class EndpointRoom extends _isc.EndpointRef {
  EndpointRoom(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'room';

  /// Creates a new quiz room and returns the host's [Participant] record
  /// (including the server-issued `sessionToken`) and the [Room] details.
  ///
  /// Note: `Room.hostToken` is returned only to the host creator here so the
  /// host can authorize `startRoom` and `endRoom`.
  _ida.Future<_ixejo5lm.Room> createRoom(String hostName) =>
      caller.callServerEndpoint<_ixejo5lm.Room>(
        'room',
        'createRoom',
        {'hostName': hostName},
      );

  /// Joins an existing waiting room by [roomCode] and returns the created
  /// [Participant] (including its server-issued `sessionToken`).
  _ida.Future<_i3ey4dse.Participant> joinRoom(
    String roomCode,
    String playerName,
  ) => caller.callServerEndpoint<_i3ey4dse.Participant>(
    'room',
    'joinRoom',
    {
      'roomCode': roomCode,
      'playerName': playerName,
    },
  );

  /// Returns public room details for [roomCode], or `null` if not found.
  _ida.Future<_ixejo5lm.Room?> getRoomDetails(String roomCode) =>
      caller.callServerEndpoint<_ixejo5lm.Room?>(
        'room',
        'getRoomDetails',
        {'roomCode': roomCode},
      );

  /// Returns all participants currently registered in [roomId].
  _ida.Future<List<_i3ey4dse.Participant>> getParticipants(int roomId) =>
      caller.callServerEndpoint<List<_i3ey4dse.Participant>>(
        'room',
        'getParticipants',
        {'roomId': roomId},
      );

  /// Transitions a waiting room to `inProgress` (host only).
  _ida.Future<_ixejo5lm.Room> startRoom(
    int roomId,
    String hostToken,
  ) => caller.callServerEndpoint<_ixejo5lm.Room>(
    'room',
    'startRoom',
    {
      'roomId': roomId,
      'hostToken': hostToken,
    },
  );

  /// Transitions a room to `ended` (host only).
  _ida.Future<_ixejo5lm.Room> endRoom(
    int roomId,
    String hostToken,
  ) => caller.callServerEndpoint<_ixejo5lm.Room>(
    'room',
    'endRoom',
    {
      'roomId': roomId,
      'hostToken': hostToken,
    },
  );

  /// Leaves a room (verified by [sessionToken]).
  _ida.Future<void> leaveRoom(
    int roomId,
    int participantId,
    String sessionToken,
  ) => caller.callServerEndpoint<void>(
    'room',
    'leaveRoom',
    {
      'roomId': roomId,
      'participantId': participantId,
      'sessionToken': sessionToken,
    },
  );

  /// Streams real-time [RoomEvent] updates for [roomId].
  ///
  /// Verify exact Serverpod streaming syntax against your installed
  /// `serverpod_cli` version when running `serverpod generate`.
  _ida.Stream<_idoxnwsy.RoomEvent> watchRoom(int roomId) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_idoxnwsy.RoomEvent>,
        _idoxnwsy.RoomEvent
      >(
        'room',
        'watchRoom',
        {'roomId': roomId},
        {},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointRoom room = EndpointRoom(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {'room': room};

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}

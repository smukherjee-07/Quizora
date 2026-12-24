import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/room_service.dart';

/// Serverpod endpoint for room creation, joining, lifecycle, and lobby streaming.
class RoomEndpoint extends Endpoint {
  final RoomService _roomService = RoomService();

  /// Creates a new quiz room and returns the host's [Participant] record
  /// (including the server-issued `sessionToken`) and the [Room] details.
  ///
  /// Note: `Room.hostToken` is returned only to the host creator here so the
  /// host can authorize `startRoom` and `endRoom`.
  Future<Room> createRoom(Session session, String hostName) async {
    final result = await _roomService.createRoom(session, hostName);
    return result.room;
  }

  /// Joins an existing waiting room by [roomCode] and returns the created
  /// [Participant] (including its server-issued `sessionToken`).
  Future<Participant> joinRoom(
    Session session,
    String roomCode,
    String playerName,
  ) async {
    final result = await _roomService.joinRoom(session, roomCode, playerName);
    return result.participant;
  }

  /// Returns public room details for [roomCode], or `null` if not found.
  Future<Room?> getRoomDetails(Session session, String roomCode) {
    return _roomService.getRoomDetails(session, roomCode);
  }

  /// Returns all participants currently registered in [roomId].
  Future<List<Participant>> getParticipants(Session session, int roomId) {
    return _roomService.getParticipants(session, roomId);
  }

  /// Transitions a waiting room to `inProgress` (host only).
  Future<Room> startRoom(Session session, int roomId, String hostToken) {
    return _roomService.startRoom(session, roomId, hostToken);
  }

  /// Transitions a room to `ended` (host only).
  Future<Room> endRoom(Session session, int roomId, String hostToken) {
    return _roomService.endRoom(session, roomId, hostToken);
  }

  /// Leaves a room (verified by [sessionToken]).
  Future<void> leaveRoom(
    Session session,
    int roomId,
    int participantId,
    String sessionToken,
  ) {
    return _roomService.leaveRoom(session, roomId, participantId, sessionToken);
  }

  /// Streams real-time [RoomEvent] updates for [roomId].
  ///
  /// Verify exact Serverpod streaming syntax against your installed
  /// `serverpod_cli` version when running `serverpod generate`.
  Stream<RoomEvent> watchRoom(Session session, int roomId) async* {
    final stream = session.messages.createStream<RoomEvent>(
      RoomService.channelForRoom(roomId),
    );
    await for (final event in stream) {
      yield event;
    }
  }
}

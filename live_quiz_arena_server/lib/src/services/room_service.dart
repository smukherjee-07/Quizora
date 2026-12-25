import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Business logic for room lifecycle, participant management, and lobby events.
class RoomService {
  static const String statusWaiting = 'waiting';
  static const String statusInProgress = 'inProgress';
  static const String statusEnded = 'ended';
  static const int maxParticipantsPerRoom = 200;

  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const _codeLength = 6;

  final Random _random = Random.secure();

  static String channelForRoom(int roomId) => 'room:$roomId';

  String _generateRoomCode() {
    return List.generate(
      _codeLength,
      (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
    ).join();
  }

  String _generateSecretToken() {
    final bytes = List<int>.generate(24, (_) => _random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  String _validateName(String rawName, {String label = 'Name'}) {
    final trimmed = rawName.trim();
    if (trimmed.length < 2 || trimmed.length > 24) {
      throw ArgumentError('$label must be between 2 and 24 characters.');
    }
    return trimmed;
  }

  String _normalizeRoomCode(String rawCode) {
    final normalized = rawCode.trim().toUpperCase();
    if (normalized.length != _codeLength) {
      throw ArgumentError('Room code must be $_codeLength characters.');
    }
    return normalized;
  }

  /// Redacts sensitive server tokens before returning a [Room] to non-host callers.
  Room sanitizeRoom(Room room) {
    return room.copyWith(hostToken: '');
  }

  /// Redacts sensitive session tokens before returning a [Participant] list.
  Participant sanitizeParticipant(Participant participant) {
    return participant.copyWith(sessionToken: '');
  }

  /// Creates a new room and registers the host inside a single transaction.
  Future<({Room room, Participant host})> createRoom(
    Session session,
    String hostName,
  ) async {
    final cleanHostName = _validateName(hostName, label: 'Host name');
    final now = DateTime.now().toUtc();
    final hostToken = _generateSecretToken();
    final sessionToken = _generateSecretToken();

    return session.db.transaction((transaction) async {
      String? uniqueCode;
      for (var attempt = 0; attempt < 10; attempt++) {
        final candidate = _generateRoomCode();
        final existing = await Room.db.findFirstRow(
          session,
          where: (r) => r.code.equals(candidate),
          transaction: transaction,
        );
        if (existing == null) {
          uniqueCode = candidate;
          break;
        }
      }

      if (uniqueCode == null) {
        throw StateError(
          'Unable to generate a unique room code. Please retry.',
        );
      }

      final insertedRoom = await Room.db.insertRow(
        session,
        Room(
          code: uniqueCode,
          hostParticipantId: null,
          hostToken: hostToken,
          status: statusWaiting,
          selectedGenre: null,
          createdAt: now,
          startedAt: null,
          endedAt: null,
        ),
        transaction: transaction,
      );

      final host = await Participant.db.insertRow(
        session,
        Participant(
          roomId: insertedRoom.id!,
          displayName: cleanHostName,
          sessionToken: sessionToken,
          isHost: true,
          isConnected: true,
          score: 0,
          joinedAt: now,
        ),
        transaction: transaction,
      );

      final updatedRoom = await Room.db.updateRow(
        session,
        insertedRoom.copyWith(hostParticipantId: host.id),
        transaction: transaction,
      );

      return (room: updatedRoom, host: host);
    });
  }

  /// Adds a player to an existing waiting room and broadcasts `playerJoined`.
  Future<({Room room, Participant participant})> joinRoom(
    Session session,
    String roomCode,
    String playerName,
  ) async {
    final normalizedCode = _normalizeRoomCode(roomCode);
    final cleanName = _validateName(playerName, label: 'Player name');
    final now = DateTime.now().toUtc();
    final sessionToken = _generateSecretToken();

    final result = await session.db.transaction((transaction) async {
      final room = await Room.db.findFirstRow(
        session,
        where: (r) => r.code.equals(normalizedCode),
        transaction: transaction,
      );

      if (room == null) {
        throw ArgumentError('Room "$normalizedCode" was not found.');
      }
      if (room.status != statusWaiting) {
        throw StateError(
          'Room "$normalizedCode" is no longer accepting new players (status: ${room.status}).',
        );
      }

      final existingParticipants = await Participant.db.find(
        session,
        where: (p) => p.roomId.equals(room.id!),
        transaction: transaction,
      );

      if (existingParticipants.length >= maxParticipantsPerRoom) {
        throw StateError(
          'Room "$normalizedCode" is full (max $maxParticipantsPerRoom participants).',
        );
      }

      final duplicate = existingParticipants.any(
        (p) => p.displayName.toLowerCase() == cleanName.toLowerCase(),
      );
      if (duplicate) {
        throw ArgumentError(
          'The name "$cleanName" is already taken in room "$normalizedCode".',
        );
      }

      final participant = await Participant.db.insertRow(
        session,
        Participant(
          roomId: room.id!,
          displayName: cleanName,
          sessionToken: sessionToken,
          isHost: false,
          isConnected: true,
          score: 0,
          joinedAt: now,
        ),
        transaction: transaction,
      );

      return (room: room, participant: participant);
    });

    await _broadcastEvent(
      session,
      RoomEvent(
        roomId: result.room.id!,
        roomCode: result.room.code,
        eventType: 'playerJoined',
        participantId: result.participant.id,
        participantName: result.participant.displayName,
        roomStatus: result.room.status,
        timestamp: now,
      ),
    );

    return (
      room: sanitizeRoom(result.room),
      participant: result.participant,
    );
  }

  /// Retrieves public room details by room code.
  Future<Room?> getRoomDetails(Session session, String roomCode) async {
    final normalizedCode = _normalizeRoomCode(roomCode);
    final room = await Room.db.findFirstRow(
      session,
      where: (r) => r.code.equals(normalizedCode),
    );
    return room == null ? null : sanitizeRoom(room);
  }

  /// Retrieves sanitized participants for a room ordered by join time.
  Future<List<Participant>> getParticipants(Session session, int roomId) async {
    final participants = await Participant.db.find(
      session,
      where: (p) => p.roomId.equals(roomId),
      orderBy: (p) => p.joinedAt,
    );
    return participants.map(sanitizeParticipant).toList();
  }

  /// Starts a waiting room after verifying the server-issued `hostToken`.
  Future<Room> startRoom(
    Session session,
    int roomId,
    String hostToken,
  ) async {
    final now = DateTime.now().toUtc();

    final updated = await session.db.transaction((transaction) async {
      final room = await Room.db.findById(
        session,
        roomId,
        transaction: transaction,
      );
      if (room == null) {
        throw ArgumentError('Room not found.');
      }
      if (hostToken.isEmpty || room.hostToken != hostToken) {
        throw StateError('Only the room host can start the room.');
      }
      if (room.status != statusWaiting) {
        throw StateError(
          'Room cannot be started from status "${room.status}".',
        );
      }
      if (room.selectedGenre == null || room.selectedGenre!.trim().isEmpty) {
        throw StateError('Select a quiz genre before starting the room.');
      }

      final activeQuiz = await Quiz.db.findFirstRow(
        session,
        where: (q) =>
            q.roomId.equals(roomId) & q.status.equals(statusInProgress),
        transaction: transaction,
      );
      if (activeQuiz != null) {
        throw StateError('A quiz is already in progress for this room.');
      }

      final pendingQuiz = await Quiz.db.findFirstRow(
        session,
        where: (q) => q.roomId.equals(roomId) & q.status.equals('pending'),
        orderBy: (q) => q.createdAt.desc(),
        transaction: transaction,
      );
      if (pendingQuiz == null) {
        throw StateError('Save a quiz genre before starting the room.');
      }

      return Room.db.updateRow(
        session,
        room.copyWith(status: statusInProgress, startedAt: now),
        transaction: transaction,
      );
    });

    await _broadcastEvent(
      session,
      RoomEvent(
        roomId: updated.id!,
        roomCode: updated.code,
        eventType: 'roomStarted',
        roomStatus: updated.status,
        timestamp: now,
      ),
    );

    return sanitizeRoom(updated);
  }

  /// Ends a room after verifying the server-issued `hostToken`.
  Future<Room> endRoom(
    Session session,
    int roomId,
    String hostToken,
  ) async {
    final now = DateTime.now().toUtc();

    final result = await session.db.transaction((transaction) async {
      final room = await Room.db.findById(
        session,
        roomId,
        transaction: transaction,
      );
      if (room == null) {
        throw ArgumentError('Room not found.');
      }
      if (hostToken.isEmpty || room.hostToken != hostToken) {
        throw StateError('Only the room host can end the room.');
      }
      if (room.status == statusEnded) {
        return (room: room, alreadyEnded: true);
      }

      final endedRoom = await Room.db.updateRow(
        session,
        room.copyWith(status: statusEnded, endedAt: now),
        transaction: transaction,
      );
      return (room: endedRoom, alreadyEnded: false);
    });

    if (!result.alreadyEnded) {
      await _broadcastEvent(
        session,
        RoomEvent(
          roomId: result.room.id!,
          roomCode: result.room.code,
          eventType: 'roomEnded',
          roomStatus: result.room.status,
          timestamp: now,
        ),
      );
    }

    return sanitizeRoom(result.room);
  }

  /// Marks a participant as disconnected (verified by `sessionToken`) and broadcasts `playerLeft`.
  Future<void> leaveRoom(
    Session session,
    int roomId,
    int participantId,
    String sessionToken,
  ) async {
    final now = DateTime.now().toUtc();

    final info = await session.db.transaction((transaction) async {
      final room = await Room.db.findById(
        session,
        roomId,
        transaction: transaction,
      );
      if (room == null) {
        throw ArgumentError('Room not found.');
      }

      final participant = await Participant.db.findById(
        session,
        participantId,
        transaction: transaction,
      );
      if (participant == null || participant.roomId != roomId) {
        throw ArgumentError('Participant not found in this room.');
      }
      final isValidParticipantToken =
          sessionToken.isNotEmpty && participant.sessionToken == sessionToken;
      final isValidHostToken =
          participant.isHost &&
          sessionToken.isNotEmpty &&
          room.hostToken == sessionToken;
      if (!isValidParticipantToken && !isValidHostToken) {
        throw StateError('Invalid participant session token.');
      }

      if (room.status == statusWaiting && !participant.isHost) {
        await Participant.db.deleteRow(
          session,
          participant,
          transaction: transaction,
        );
      } else {
        await Participant.db.updateRow(
          session,
          participant.copyWith(isConnected: false),
          transaction: transaction,
        );
      }

      return (room: room, participant: participant);
    });

    await _broadcastEvent(
      session,
      RoomEvent(
        roomId: info.room.id!,
        roomCode: info.room.code,
        eventType: 'playerLeft',
        participantId: info.participant.id,
        participantName: info.participant.displayName,
        roomStatus: info.room.status,
        timestamp: now,
      ),
    );
  }

  Future<void> _broadcastEvent(Session session, RoomEvent event) async {
    await session.messages.postMessage(
      channelForRoom(event.roomId),
      event,
    );
  }
}

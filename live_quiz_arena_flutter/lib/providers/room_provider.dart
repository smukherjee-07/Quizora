import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:live_quiz_arena_client/live_quiz_arena_client.dart';

import '../core/serverpod_client.dart';

/// Immutable state for Person 1's room & lobby flow.
class RoomState {
  const RoomState({
    this.room,
    this.currentParticipant,
    this.participants = const [],
    this.hostToken,
    this.sessionToken,
    this.isLoading = false,
    this.errorMessage,
  });

  final Room? room;
  final Participant? currentParticipant;
  final List<Participant> participants;
  final String? hostToken;
  final String? sessionToken;
  final bool isLoading;
  final String? errorMessage;

  bool get isHost => hostToken != null && hostToken!.isNotEmpty;

  RoomState copyWith({
    Room? room,
    Participant? currentParticipant,
    List<Participant>? participants,
    String? hostToken,
    String? sessionToken,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearRoom = false,
  }) {
    return RoomState(
      room: clearRoom ? null : (room ?? this.room),
      currentParticipant: clearRoom
          ? null
          : (currentParticipant ?? this.currentParticipant),
      participants: clearRoom ? const [] : (participants ?? this.participants),
      hostToken: clearRoom ? null : (hostToken ?? this.hostToken),
      sessionToken: clearRoom ? null : (sessionToken ?? this.sessionToken),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class RoomNotifier extends StateNotifier<RoomState> {
  RoomNotifier() : super(const RoomState());

  StreamSubscription<RoomEvent>? _roomSubscription;

  Future<String?> createRoom(String hostName) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final createdRoom = await client.room.createRoom(hostName);
      final participants = await client.room.getParticipants(createdRoom.id!);
      final hostParticipant = participants
          .where((p) => p.id == createdRoom.hostParticipantId)
          .firstOrNull;

      state = state.copyWith(
        room: createdRoom,
        currentParticipant: hostParticipant,
        participants: participants,
        hostToken: createdRoom.hostToken,
        isLoading: false,
      );

      _subscribeToRoom(createdRoom.id!);
      return createdRoom.code;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<String?> joinRoom(String roomCode, String playerName) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final participant = await client.room.joinRoom(roomCode, playerName);
      final room = await client.room.getRoomDetails(roomCode);
      if (room == null || room.id == null) {
        throw StateError('Room details could not be loaded.');
      }
      final participants = await client.room.getParticipants(room.id!);

      state = state.copyWith(
        room: room,
        currentParticipant: participant,
        participants: participants,
        sessionToken: participant.sessionToken,
        isLoading: false,
      );

      _subscribeToRoom(room.id!);
      return room.code;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<void> refreshLobby() async {
    final room = state.room;
    if (room == null || room.id == null) return;

    try {
      final latestRoom = await client.room.getRoomDetails(room.code);
      final participants = await client.room.getParticipants(room.id!);
      state = state.copyWith(
        room: latestRoom ?? room,
        participants: participants,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> startRoom() async {
    final room = state.room;
    final hostToken = state.hostToken;
    if (room?.id == null || hostToken == null || hostToken.isEmpty) {
      state = state.copyWith(errorMessage: 'Only the host can start the room.');
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await client.room.startRoom(room!.id!, hostToken);
      state = state.copyWith(room: updated, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> endRoom() async {
    final room = state.room;
    final hostToken = state.hostToken;
    if (room?.id == null || hostToken == null || hostToken.isEmpty) {
      state = state.copyWith(errorMessage: 'Only the host can end the room.');
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await client.room.endRoom(room!.id!, hostToken);
      state = state.copyWith(room: updated, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> leaveRoom() async {
    final room = state.room;
    final participant = state.currentParticipant;
    final token = state.sessionToken ?? state.hostToken;

    await _roomSubscription?.cancel();
    _roomSubscription = null;

    if (room?.id != null &&
        participant?.id != null &&
        token != null &&
        token.isNotEmpty) {
      try {
        await client.room.leaveRoom(room!.id!, participant!.id!, token);
      } catch (_) {
        // Best-effort leave notification on exit.
      }
    }

    state = state.copyWith(clearRoom: true, clearError: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void _subscribeToRoom(int roomId) {
    _roomSubscription?.cancel();
    _roomSubscription = client.room
        .watchRoom(roomId)
        .listen(
          (event) {
            if (event.eventType == 'playerJoined' ||
                event.eventType == 'playerLeft' ||
                event.eventType == 'roomStarted' ||
                event.eventType == 'roomEnded') {
              refreshLobby();
            }
          },
          onError: (Object error) {
            state = state.copyWith(errorMessage: error.toString());
          },
        );
  }

  @override
  void dispose() {
    _roomSubscription?.cancel();
    super.dispose();
  }
}

final roomProvider = StateNotifierProvider<RoomNotifier, RoomState>((ref) {
  return RoomNotifier();
});

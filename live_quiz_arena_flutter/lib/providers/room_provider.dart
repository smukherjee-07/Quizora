import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:live_quiz_arena_client/live_quiz_arena_client.dart';

import '../core/room_session_storage.dart';
import '../core/serverpod_client.dart';

/// Immutable state for Person 1's room & lobby flow, including persisted
/// session metadata for accidental-back and refresh rejoin.
class RoomState {
  const RoomState({
    this.room,
    this.currentParticipant,
    this.participants = const [],
    this.hostToken,
    this.sessionToken,
    this.savedSession,
    this.isCheckingSavedSession = false,
    this.isRejoining = false,
    this.isLoading = false,
    this.errorMessage,
  });

  final Room? room;
  final Participant? currentParticipant;
  final List<Participant> participants;
  final String? hostToken;
  final String? sessionToken;
  final StoredRoomSession? savedSession;
  final bool isCheckingSavedSession;
  final bool isRejoining;
  final bool isLoading;
  final String? errorMessage;

  bool get isHost => hostToken != null && hostToken!.isNotEmpty;

  bool get hasRejoinableSession {
    final saved = savedSession;
    return saved != null &&
        (saved.roomStatus == null || saved.roomStatus != 'ended');
  }

  RoomState copyWith({
    Room? room,
    Participant? currentParticipant,
    List<Participant>? participants,
    String? hostToken,
    String? sessionToken,
    StoredRoomSession? savedSession,
    bool? isCheckingSavedSession,
    bool? isRejoining,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearRoom = false,
    bool clearSavedSession = false,
  }) {
    return RoomState(
      room: clearRoom ? null : (room ?? this.room),
      currentParticipant: clearRoom
          ? null
          : (currentParticipant ?? this.currentParticipant),
      participants: clearRoom ? const [] : (participants ?? this.participants),
      hostToken: clearRoom ? null : (hostToken ?? this.hostToken),
      sessionToken: clearRoom ? null : (sessionToken ?? this.sessionToken),
      savedSession: clearSavedSession
          ? null
          : (savedSession ?? this.savedSession),
      isCheckingSavedSession:
          isCheckingSavedSession ?? this.isCheckingSavedSession,
      isRejoining: isRejoining ?? this.isRejoining,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class RoomNotifier extends StateNotifier<RoomState> {
  RoomNotifier({RoomSessionStorage? storage})
    : _storage = storage ?? RoomSessionStorage(),
      super(const RoomState());

  final RoomSessionStorage _storage;
  StreamSubscription<RoomEvent>? _roomSubscription;

  /// Loads any persisted active room session and validates its current status
  /// against the server. Clears storage automatically if the room has ended
  /// or no longer exists.
  Future<void> checkSavedSession() async {
    if (state.isCheckingSavedSession) return;

    state = state.copyWith(isCheckingSavedSession: true);
    try {
      final stored = await _storage.load();
      if (stored == null) {
        if (!mounted) return;
        state = state.copyWith(
          isCheckingSavedSession: false,
          clearSavedSession: true,
        );
        return;
      }

      final latestRoom = await client.room.getRoomDetails(stored.roomCode);
      if (!mounted) return;

      if (latestRoom == null ||
          latestRoom.id != stored.roomId ||
          latestRoom.status == 'ended') {
        await _storage.clear();
        if (!mounted) return;
        state = state.copyWith(
          isCheckingSavedSession: false,
          clearSavedSession: true,
        );
        return;
      }

      final updatedStored = stored.copyWith(roomStatus: latestRoom.status);
      await _storage.save(updatedStored);
      if (!mounted) return;

      state = state.copyWith(
        savedSession: updatedStored,
        isCheckingSavedSession: false,
      );
    } catch (_) {
      // Keep any locally saved session visible if the network temporarily fails.
      final fallback = await _storage.load();
      if (!mounted) return;
      state = state.copyWith(
        savedSession: fallback,
        isCheckingSavedSession: false,
      );
    }
  }

  /// Restores the saved room session from the backend and re-subscribes to
  /// real-time room updates. Returns the latest [Room] on success so callers
  /// can route to Lobby (`waiting`) or QuestionScreen (`inProgress`).
  Future<Room?> rejoinSavedRoom() async {
    final stored = state.savedSession ?? await _storage.load();
    if (stored == null) {
      state = state.copyWith(clearSavedSession: true);
      return null;
    }

    state = state.copyWith(isRejoining: true, clearError: true);
    try {
      final latestRoom = await client.room.getRoomDetails(stored.roomCode);
      if (latestRoom == null || latestRoom.id != stored.roomId) {
        await _storage.clear();
        if (!mounted) return null;
        state = state.copyWith(
          isRejoining: false,
          clearSavedSession: true,
          clearRoom: true,
          errorMessage: 'That room is no longer available.',
        );
        return null;
      }

      if (latestRoom.status == 'ended') {
        await _storage.clear();
        if (!mounted) return null;
        state = state.copyWith(
          isRejoining: false,
          clearSavedSession: true,
          clearRoom: true,
          errorMessage: 'That room has already ended.',
        );
        return null;
      }

      final participants = await client.room.getParticipants(latestRoom.id!);
      final matchedParticipant = participants
          .where((p) => p.id == stored.participantId)
          .firstOrNull;

      if (matchedParticipant == null && !stored.isHost) {
        await _storage.clear();
        if (!mounted) return null;
        state = state.copyWith(
          isRejoining: false,
          clearSavedSession: true,
          clearRoom: true,
          errorMessage: 'You are no longer registered in that room.',
        );
        return null;
      }

      final restoredParticipant =
          (matchedParticipant ??
                  Participant(
                    id: stored.participantId,
                    roomId: latestRoom.id!,
                    displayName: stored.displayName ?? 'Player',
                    sessionToken: stored.sessionToken,
                    isHost: stored.isHost,
                    isConnected: true,
                    score: 0,
                    joinedAt: DateTime.now().toUtc(),
                  ))
              .copyWith(sessionToken: stored.sessionToken);

      final effectiveRoom = stored.isHost && stored.hostToken != null
          ? latestRoom.copyWith(hostToken: stored.hostToken!)
          : latestRoom;

      final updatedStored = stored.copyWith(
        roomStatus: latestRoom.status,
        displayName: restoredParticipant.displayName,
      );
      await _storage.save(updatedStored);
      if (!mounted) return null;

      state = state.copyWith(
        room: effectiveRoom,
        currentParticipant: restoredParticipant,
        participants: participants,
        hostToken: stored.isHost ? stored.hostToken : null,
        sessionToken: stored.sessionToken,
        savedSession: updatedStored,
        isRejoining: false,
      );

      _subscribeToRoom(latestRoom.id!);
      return effectiveRoom;
    } catch (e) {
      if (!mounted) return null;
      state = state.copyWith(
        isRejoining: false,
        errorMessage: 'Could not rejoin room: $e',
      );
      return null;
    }
  }

  /// Dismisses the Rejoin banner on Home and clears persisted session metadata
  /// locally (does not remove the participant from the backend room).
  Future<void> dismissSavedSession() async {
    await _storage.clear();
    if (!mounted) return;
    state = state.copyWith(clearSavedSession: true, clearError: true);
  }

  Future<void> clearPersistedSession() async {
    await _storage.clear();
    if (!mounted) return;
    state = state.copyWith(clearSavedSession: true);
  }

  Future<String?> createRoom(String hostName) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final createdRoom = await client.room.createRoom(hostName);
      final participants = await client.room.getParticipants(createdRoom.id!);
      final hostParticipant = participants
          .where((p) => p.id == createdRoom.hostParticipantId)
          .firstOrNull;

      final stored = StoredRoomSession(
        roomId: createdRoom.id!,
        roomCode: createdRoom.code,
        participantId:
            hostParticipant?.id ?? createdRoom.hostParticipantId ?? 0,
        sessionToken: createdRoom.hostToken,
        isHost: true,
        hostToken: createdRoom.hostToken,
        displayName: hostParticipant?.displayName ?? hostName.trim(),
        roomStatus: createdRoom.status,
      );
      await _storage.save(stored);

      state = state.copyWith(
        room: createdRoom,
        currentParticipant: hostParticipant,
        participants: participants,
        hostToken: createdRoom.hostToken,
        sessionToken: createdRoom.hostToken,
        savedSession: stored,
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

      final stored = StoredRoomSession(
        roomId: room.id!,
        roomCode: room.code,
        participantId: participant.id ?? 0,
        sessionToken: participant.sessionToken,
        isHost: false,
        displayName: participant.displayName,
        roomStatus: room.status,
      );
      await _storage.save(stored);

      state = state.copyWith(
        room: room,
        currentParticipant: participant,
        participants: participants,
        sessionToken: participant.sessionToken,
        savedSession: stored,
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
      final effectiveRoom = latestRoom ?? room;

      if (effectiveRoom.status == 'ended') {
        await _storage.clear();
        if (!mounted) return;
        state = state.copyWith(
          room: effectiveRoom,
          participants: participants,
          clearSavedSession: true,
        );
        return;
      }

      StoredRoomSession? nextSaved = state.savedSession;
      if (nextSaved != null && nextSaved.roomId == effectiveRoom.id) {
        nextSaved = nextSaved.copyWith(roomStatus: effectiveRoom.status);
        await _storage.save(nextSaved);
      }

      if (!mounted) return;
      state = state.copyWith(
        room: effectiveRoom,
        participants: participants,
        savedSession: nextSaved,
      );
    } catch (e) {
      if (!mounted) return;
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
      final nextSaved = state.savedSession?.copyWith(
        roomStatus: updated.status,
      );
      if (nextSaved != null) {
        await _storage.save(nextSaved);
      }
      state = state.copyWith(
        room: updated,
        savedSession: nextSaved,
        isLoading: false,
      );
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
      await _storage.clear();
      state = state.copyWith(
        room: updated,
        clearSavedSession: true,
        isLoading: false,
      );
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

    await _storage.clear();
    state = state.copyWith(
      clearRoom: true,
      clearSavedSession: true,
      clearError: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Clears persisted session storage, cancels the active `watchRoom` stream,
  /// and resets local room state without issuing a `leaveRoom` RPC (used when
  /// a quiz or room has already ended).
  Future<void> cleanupSessionAndStreams() async {
    await _roomSubscription?.cancel();
    _roomSubscription = null;
    await _storage.clear();
    if (!mounted) return;
    state = state.copyWith(
      clearRoom: true,
      clearSavedSession: true,
      clearError: true,
    );
  }

  /// Cancels the active `watchRoom` stream and clears persisted storage while
  /// keeping in-memory auth tokens long enough to display the Final Leaderboard.
  Future<void> closeStreamAndClearStorage() async {
    await _roomSubscription?.cancel();
    _roomSubscription = null;
    await _storage.clear();
    if (!mounted) return;
    state = state.copyWith(clearSavedSession: true);
  }

  /// Immediately updates a participant's score in local state so the live
  /// leaderboard reflects points before the next server fetch completes.
  void updateParticipantScore(int participantId, int totalScore) {
    final updated = state.participants.map((p) {
      if (p.id == participantId) {
        return p.copyWith(score: totalScore);
      }
      return p;
    }).toList();

    final current = state.currentParticipant;
    state = state.copyWith(
      participants: updated,
      currentParticipant: current?.id == participantId
          ? current!.copyWith(score: totalScore)
          : current,
    );
  }

  /// Refreshes only the participants list (including live scores) for the
  /// active room without waiting on room detail metadata.
  Future<void> refreshParticipants() async {
    final roomId = state.room?.id;
    if (roomId == null) return;
    try {
      final participants = await client.room.getParticipants(roomId);
      if (!mounted) return;
      final currentId = state.currentParticipant?.id;
      final matched = currentId == null
          ? null
          : participants.where((p) => p.id == currentId).firstOrNull;
      state = state.copyWith(
        participants: participants,
        currentParticipant: matched != null && state.currentParticipant != null
            ? matched.copyWith(
                sessionToken: state.currentParticipant!.sessionToken,
              )
            : state.currentParticipant,
      );
    } catch (_) {
      // Keep last known standings if a background poll transiently fails.
    }
  }

  void _subscribeToRoom(int roomId) {
    _roomSubscription?.cancel();
    _roomSubscription = client.room
        .watchRoom(roomId)
        .listen(
          (event) {
            if (event.eventType == 'roomEnded') {
              closeStreamAndClearStorage();
              refreshLobby();
            } else if (event.eventType == 'playerJoined' ||
                event.eventType == 'playerLeft' ||
                event.eventType == 'roomStarted') {
              refreshLobby();
            } else if (event.eventType == 'leaderboardUpdated' ||
                event.eventType == 'answerSubmitted' ||
                event.eventType == 'scoreUpdated' ||
                event.eventType == 'questionShown' ||
                event.eventType == 'quizStarted') {
              refreshParticipants();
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

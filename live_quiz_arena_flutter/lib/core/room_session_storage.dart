import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persisted metadata allowing a host or participant to rejoin an active room
/// after accidental back navigation or a browser refresh.
class StoredRoomSession {
  const StoredRoomSession({
    required this.roomId,
    required this.roomCode,
    required this.participantId,
    required this.sessionToken,
    required this.isHost,
    this.hostToken,
    this.displayName,
    this.roomStatus,
  });

  final int roomId;
  final String roomCode;
  final int participantId;
  final String sessionToken;
  final bool isHost;
  final String? hostToken;
  final String? displayName;
  final String? roomStatus;

  StoredRoomSession copyWith({
    String? roomStatus,
    String? displayName,
  }) {
    return StoredRoomSession(
      roomId: roomId,
      roomCode: roomCode,
      participantId: participantId,
      sessionToken: sessionToken,
      isHost: isHost,
      hostToken: hostToken,
      displayName: displayName ?? this.displayName,
      roomStatus: roomStatus ?? this.roomStatus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomId': roomId,
      'roomCode': roomCode,
      'participantId': participantId,
      'sessionToken': sessionToken,
      'isHost': isHost,
      'hostToken': hostToken,
      'displayName': displayName,
      'roomStatus': roomStatus,
    };
  }

  static StoredRoomSession? fromJson(Map<String, dynamic> json) {
    final roomId = json['roomId'];
    final roomCode = json['roomCode'];
    final participantId = json['participantId'];
    final sessionToken = json['sessionToken'];
    final isHost = json['isHost'];

    if (roomId is! int ||
        roomCode is! String ||
        roomCode.trim().isEmpty ||
        participantId is! int ||
        sessionToken is! String ||
        isHost is! bool) {
      return null;
    }

    final hostToken = json['hostToken'];
    final displayName = json['displayName'];
    final roomStatus = json['roomStatus'];

    return StoredRoomSession(
      roomId: roomId,
      roomCode: roomCode.trim().toUpperCase(),
      participantId: participantId,
      sessionToken: sessionToken,
      isHost: isHost,
      hostToken: hostToken is String && hostToken.isNotEmpty ? hostToken : null,
      displayName: displayName is String && displayName.isNotEmpty
          ? displayName
          : null,
      roomStatus: roomStatus is String && roomStatus.isNotEmpty
          ? roomStatus
          : null,
    );
  }
}

/// Web-safe persistence wrapper backed by `SharedPreferences` (`localStorage` on web).
class RoomSessionStorage {
  static const String _storageKey = 'quizora_active_room_session_v1';

  Future<void> save(StoredRoomSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(session.toJson()));
    } catch (_) {
      // Best-effort local persistence; ignore storage quota/privacy failures.
    }
  }

  Future<StoredRoomSession?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await clear();
        return null;
      }
      final parsed = StoredRoomSession.fromJson(decoded);
      if (parsed == null) {
        await clear();
      }
      return parsed;
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {
      // Ignore storage removal errors.
    }
  }
}

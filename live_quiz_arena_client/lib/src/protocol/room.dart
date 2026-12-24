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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class Room
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Room._({
    this.id,
    required this.code,
    this.hostParticipantId,
    required this.hostToken,
    required this.status,
    this.selectedGenre,
    required this.createdAt,
    this.startedAt,
    this.endedAt,
  });

  factory Room({
    int? id,
    required String code,
    int? hostParticipantId,
    required String hostToken,
    required String status,
    String? selectedGenre,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
  }) = _RoomImpl;

  factory Room.fromJson(Map<String, dynamic> jsonSerialization) {
    return Room(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      hostParticipantId: jsonSerialization['hostParticipantId'] as int?,
      hostToken: jsonSerialization['hostToken'] as String,
      status: jsonSerialization['status'] as String,
      selectedGenre: jsonSerialization['selectedGenre'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String code;

  int? hostParticipantId;

  String hostToken;

  String status;

  String? selectedGenre;

  DateTime createdAt;

  DateTime? startedAt;

  DateTime? endedAt;

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Room copyWith({
    int? id,
    String? code,
    int? hostParticipantId,
    String? hostToken,
    String? status,
    String? selectedGenre,
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'code': code,
      if (hostParticipantId != null) 'hostParticipantId': hostParticipantId,
      'hostToken': hostToken,
      'status': status,
      if (selectedGenre != null) 'selectedGenre': selectedGenre,
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'code': code,
      if (hostParticipantId != null) 'hostParticipantId': hostParticipantId,
      'hostToken': hostToken,
      'status': status,
      if (selectedGenre != null) 'selectedGenre': selectedGenre,
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomImpl extends Room {
  _RoomImpl({
    int? id,
    required String code,
    int? hostParticipantId,
    required String hostToken,
    required String status,
    String? selectedGenre,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
  }) : super._(
         id: id,
         code: code,
         hostParticipantId: hostParticipantId,
         hostToken: hostToken,
         status: status,
         selectedGenre: selectedGenre,
         createdAt: createdAt,
         startedAt: startedAt,
         endedAt: endedAt,
       );

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Room copyWith({
    Object? id = _Undefined,
    String? code,
    Object? hostParticipantId = _Undefined,
    String? hostToken,
    String? status,
    Object? selectedGenre = _Undefined,
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  }) {
    return Room(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      hostParticipantId: hostParticipantId is int?
          ? hostParticipantId
          : this.hostParticipantId,
      hostToken: hostToken ?? this.hostToken,
      status: status ?? this.status,
      selectedGenre: selectedGenre is String?
          ? selectedGenre
          : this.selectedGenre,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt is _isc.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      endedAt: endedAt is _isc.UndefinedSentinel ? this.endedAt : endedAt,
    );
  }
}

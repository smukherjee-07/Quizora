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

abstract class RoomEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomEvent._({
    required this.roomId,
    required this.roomCode,
    required this.eventType,
    this.participantId,
    this.participantName,
    this.roomStatus,
    this.payloadJson,
    required this.timestamp,
  });

  factory RoomEvent({
    required int roomId,
    required String roomCode,
    required String eventType,
    int? participantId,
    String? participantName,
    String? roomStatus,
    String? payloadJson,
    required DateTime timestamp,
  }) = _RoomEventImpl;

  factory RoomEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomEvent(
      roomId: jsonSerialization['roomId'] as int,
      roomCode: jsonSerialization['roomCode'] as String,
      eventType: jsonSerialization['eventType'] as String,
      participantId: jsonSerialization['participantId'] as int?,
      participantName: jsonSerialization['participantName'] as String?,
      roomStatus: jsonSerialization['roomStatus'] as String?,
      payloadJson: jsonSerialization['payloadJson'] as String?,
      timestamp: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
    );
  }

  int roomId;

  String roomCode;

  String eventType;

  int? participantId;

  String? participantName;

  String? roomStatus;

  String? payloadJson;

  DateTime timestamp;

  /// Returns a shallow copy of this [RoomEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomEvent copyWith({
    int? roomId,
    String? roomCode,
    String? eventType,
    int? participantId,
    String? participantName,
    String? roomStatus,
    String? payloadJson,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomEvent',
      'roomId': roomId,
      'roomCode': roomCode,
      'eventType': eventType,
      if (participantId != null) 'participantId': participantId,
      if (participantName != null) 'participantName': participantName,
      if (roomStatus != null) 'roomStatus': roomStatus,
      if (payloadJson != null) 'payloadJson': payloadJson,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomEvent',
      'roomId': roomId,
      'roomCode': roomCode,
      'eventType': eventType,
      if (participantId != null) 'participantId': participantId,
      if (participantName != null) 'participantName': participantName,
      if (roomStatus != null) 'roomStatus': roomStatus,
      if (payloadJson != null) 'payloadJson': payloadJson,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomEventImpl extends RoomEvent {
  _RoomEventImpl({
    required int roomId,
    required String roomCode,
    required String eventType,
    int? participantId,
    String? participantName,
    String? roomStatus,
    String? payloadJson,
    required DateTime timestamp,
  }) : super._(
         roomId: roomId,
         roomCode: roomCode,
         eventType: eventType,
         participantId: participantId,
         participantName: participantName,
         roomStatus: roomStatus,
         payloadJson: payloadJson,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [RoomEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomEvent copyWith({
    int? roomId,
    String? roomCode,
    String? eventType,
    Object? participantId = _Undefined,
    Object? participantName = _Undefined,
    Object? roomStatus = _Undefined,
    Object? payloadJson = _Undefined,
    DateTime? timestamp,
  }) {
    return RoomEvent(
      roomId: roomId ?? this.roomId,
      roomCode: roomCode ?? this.roomCode,
      eventType: eventType ?? this.eventType,
      participantId: participantId is int? ? participantId : this.participantId,
      participantName: participantName is String?
          ? participantName
          : this.participantName,
      roomStatus: roomStatus is String? ? roomStatus : this.roomStatus,
      payloadJson: payloadJson is String? ? payloadJson : this.payloadJson,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

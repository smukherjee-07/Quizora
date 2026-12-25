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

abstract class Quiz
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Quiz._({
    this.id,
    required this.roomId,
    required this.genre,
    required this.status,
    required this.totalQuestions,
    required this.currentQuestionIndex,
    this.currentQuestionId,
    required this.timePerQuestionSeconds,
    this.questionStartedAt,
    this.questionEndsAt,
    required this.createdAt,
    this.startedAt,
    this.endedAt,
  });

  factory Quiz({
    int? id,
    required int roomId,
    required String genre,
    required String status,
    required int totalQuestions,
    required int currentQuestionIndex,
    int? currentQuestionId,
    required int timePerQuestionSeconds,
    DateTime? questionStartedAt,
    DateTime? questionEndsAt,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
  }) = _QuizImpl;

  factory Quiz.fromJson(Map<String, dynamic> jsonSerialization) {
    return Quiz(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      genre: jsonSerialization['genre'] as String,
      status: jsonSerialization['status'] as String,
      totalQuestions: jsonSerialization['totalQuestions'] as int,
      currentQuestionIndex: jsonSerialization['currentQuestionIndex'] as int,
      currentQuestionId: jsonSerialization['currentQuestionId'] as int?,
      timePerQuestionSeconds:
          jsonSerialization['timePerQuestionSeconds'] as int,
      questionStartedAt: jsonSerialization['questionStartedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['questionStartedAt'],
            ),
      questionEndsAt: jsonSerialization['questionEndsAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['questionEndsAt'],
            ),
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

  int roomId;

  String genre;

  String status;

  int totalQuestions;

  int currentQuestionIndex;

  int? currentQuestionId;

  int timePerQuestionSeconds;

  DateTime? questionStartedAt;

  DateTime? questionEndsAt;

  DateTime createdAt;

  DateTime? startedAt;

  DateTime? endedAt;

  /// Returns a shallow copy of this [Quiz]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Quiz copyWith({
    int? id,
    int? roomId,
    String? genre,
    String? status,
    int? totalQuestions,
    int? currentQuestionIndex,
    int? currentQuestionId,
    int? timePerQuestionSeconds,
    DateTime? questionStartedAt = const _isc.$UndefinedDateTime(),
    DateTime? questionEndsAt = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Quiz',
      if (id != null) 'id': id,
      'roomId': roomId,
      'genre': genre,
      'status': status,
      'totalQuestions': totalQuestions,
      'currentQuestionIndex': currentQuestionIndex,
      if (currentQuestionId != null) 'currentQuestionId': currentQuestionId,
      'timePerQuestionSeconds': timePerQuestionSeconds,
      if (questionStartedAt != null)
        'questionStartedAt': questionStartedAt?.toJson(),
      if (questionEndsAt != null) 'questionEndsAt': questionEndsAt?.toJson(),
      'createdAt': createdAt.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Quiz',
      if (id != null) 'id': id,
      'roomId': roomId,
      'genre': genre,
      'status': status,
      'totalQuestions': totalQuestions,
      'currentQuestionIndex': currentQuestionIndex,
      if (currentQuestionId != null) 'currentQuestionId': currentQuestionId,
      'timePerQuestionSeconds': timePerQuestionSeconds,
      if (questionStartedAt != null)
        'questionStartedAt': questionStartedAt?.toJson(),
      if (questionEndsAt != null) 'questionEndsAt': questionEndsAt?.toJson(),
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

class _QuizImpl extends Quiz {
  _QuizImpl({
    int? id,
    required int roomId,
    required String genre,
    required String status,
    required int totalQuestions,
    required int currentQuestionIndex,
    int? currentQuestionId,
    required int timePerQuestionSeconds,
    DateTime? questionStartedAt,
    DateTime? questionEndsAt,
    required DateTime createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
  }) : super._(
         id: id,
         roomId: roomId,
         genre: genre,
         status: status,
         totalQuestions: totalQuestions,
         currentQuestionIndex: currentQuestionIndex,
         currentQuestionId: currentQuestionId,
         timePerQuestionSeconds: timePerQuestionSeconds,
         questionStartedAt: questionStartedAt,
         questionEndsAt: questionEndsAt,
         createdAt: createdAt,
         startedAt: startedAt,
         endedAt: endedAt,
       );

  /// Returns a shallow copy of this [Quiz]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Quiz copyWith({
    Object? id = _Undefined,
    int? roomId,
    String? genre,
    String? status,
    int? totalQuestions,
    int? currentQuestionIndex,
    Object? currentQuestionId = _Undefined,
    int? timePerQuestionSeconds,
    DateTime? questionStartedAt = const _isc.$UndefinedDateTime(),
    DateTime? questionEndsAt = const _isc.$UndefinedDateTime(),
    DateTime? createdAt,
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  }) {
    return Quiz(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      genre: genre ?? this.genre,
      status: status ?? this.status,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      currentQuestionId: currentQuestionId is int?
          ? currentQuestionId
          : this.currentQuestionId,
      timePerQuestionSeconds:
          timePerQuestionSeconds ?? this.timePerQuestionSeconds,
      questionStartedAt: questionStartedAt is _isc.UndefinedSentinel
          ? this.questionStartedAt
          : questionStartedAt,
      questionEndsAt: questionEndsAt is _isc.UndefinedSentinel
          ? this.questionEndsAt
          : questionEndsAt,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt is _isc.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      endedAt: endedAt is _isc.UndefinedSentinel ? this.endedAt : endedAt,
    );
  }
}

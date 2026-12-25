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

abstract class ParticipantQuizProgress
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ParticipantQuizProgress._({
    this.id,
    required this.quizId,
    required this.roomId,
    required this.participantId,
    required this.currentQuestionIndex,
    this.currentQuestionId,
    this.questionStartedAt,
    this.questionEndsAt,
    required this.isCompleted,
    this.completedAt,
  });

  factory ParticipantQuizProgress({
    int? id,
    required int quizId,
    required int roomId,
    required int participantId,
    required int currentQuestionIndex,
    int? currentQuestionId,
    DateTime? questionStartedAt,
    DateTime? questionEndsAt,
    required bool isCompleted,
    DateTime? completedAt,
  }) = _ParticipantQuizProgressImpl;

  factory ParticipantQuizProgress.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ParticipantQuizProgress(
      id: jsonSerialization['id'] as int?,
      quizId: jsonSerialization['quizId'] as int,
      roomId: jsonSerialization['roomId'] as int,
      participantId: jsonSerialization['participantId'] as int,
      currentQuestionIndex: jsonSerialization['currentQuestionIndex'] as int,
      currentQuestionId: jsonSerialization['currentQuestionId'] as int?,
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
      isCompleted: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isCompleted'],
      ),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int quizId;

  int roomId;

  int participantId;

  int currentQuestionIndex;

  int? currentQuestionId;

  DateTime? questionStartedAt;

  DateTime? questionEndsAt;

  bool isCompleted;

  DateTime? completedAt;

  /// Returns a shallow copy of this [ParticipantQuizProgress]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ParticipantQuizProgress copyWith({
    int? id,
    int? quizId,
    int? roomId,
    int? participantId,
    int? currentQuestionIndex,
    int? currentQuestionId,
    DateTime? questionStartedAt = const _isc.$UndefinedDateTime(),
    DateTime? questionEndsAt = const _isc.$UndefinedDateTime(),
    bool? isCompleted,
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ParticipantQuizProgress',
      if (id != null) 'id': id,
      'quizId': quizId,
      'roomId': roomId,
      'participantId': participantId,
      'currentQuestionIndex': currentQuestionIndex,
      if (currentQuestionId != null) 'currentQuestionId': currentQuestionId,
      if (questionStartedAt != null)
        'questionStartedAt': questionStartedAt?.toJson(),
      if (questionEndsAt != null) 'questionEndsAt': questionEndsAt?.toJson(),
      'isCompleted': isCompleted,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ParticipantQuizProgress',
      if (id != null) 'id': id,
      'quizId': quizId,
      'roomId': roomId,
      'participantId': participantId,
      'currentQuestionIndex': currentQuestionIndex,
      if (currentQuestionId != null) 'currentQuestionId': currentQuestionId,
      if (questionStartedAt != null)
        'questionStartedAt': questionStartedAt?.toJson(),
      if (questionEndsAt != null) 'questionEndsAt': questionEndsAt?.toJson(),
      'isCompleted': isCompleted,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ParticipantQuizProgressImpl extends ParticipantQuizProgress {
  _ParticipantQuizProgressImpl({
    int? id,
    required int quizId,
    required int roomId,
    required int participantId,
    required int currentQuestionIndex,
    int? currentQuestionId,
    DateTime? questionStartedAt,
    DateTime? questionEndsAt,
    required bool isCompleted,
    DateTime? completedAt,
  }) : super._(
         id: id,
         quizId: quizId,
         roomId: roomId,
         participantId: participantId,
         currentQuestionIndex: currentQuestionIndex,
         currentQuestionId: currentQuestionId,
         questionStartedAt: questionStartedAt,
         questionEndsAt: questionEndsAt,
         isCompleted: isCompleted,
         completedAt: completedAt,
       );

  /// Returns a shallow copy of this [ParticipantQuizProgress]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ParticipantQuizProgress copyWith({
    Object? id = _Undefined,
    int? quizId,
    int? roomId,
    int? participantId,
    int? currentQuestionIndex,
    Object? currentQuestionId = _Undefined,
    DateTime? questionStartedAt = const _isc.$UndefinedDateTime(),
    DateTime? questionEndsAt = const _isc.$UndefinedDateTime(),
    bool? isCompleted,
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
  }) {
    return ParticipantQuizProgress(
      id: id is int? ? id : this.id,
      quizId: quizId ?? this.quizId,
      roomId: roomId ?? this.roomId,
      participantId: participantId ?? this.participantId,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      currentQuestionId: currentQuestionId is int?
          ? currentQuestionId
          : this.currentQuestionId,
      questionStartedAt: questionStartedAt is _isc.UndefinedSentinel
          ? this.questionStartedAt
          : questionStartedAt,
      questionEndsAt: questionEndsAt is _isc.UndefinedSentinel
          ? this.questionEndsAt
          : questionEndsAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt is _isc.UndefinedSentinel
          ? this.completedAt
          : completedAt,
    );
  }
}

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

abstract class Answer
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Answer._({
    this.id,
    required this.quizId,
    required this.roomId,
    required this.questionId,
    required this.participantId,
    required this.selectedOptionIndex,
    required this.isCorrect,
    required this.baseScore,
    required this.speedBonus,
    required this.totalScore,
    required this.responseTimeMs,
    required this.submittedAt,
  });

  factory Answer({
    int? id,
    required int quizId,
    required int roomId,
    required int questionId,
    required int participantId,
    required int selectedOptionIndex,
    required bool isCorrect,
    required int baseScore,
    required int speedBonus,
    required int totalScore,
    required int responseTimeMs,
    required DateTime submittedAt,
  }) = _AnswerImpl;

  factory Answer.fromJson(Map<String, dynamic> jsonSerialization) {
    return Answer(
      id: jsonSerialization['id'] as int?,
      quizId: jsonSerialization['quizId'] as int,
      roomId: jsonSerialization['roomId'] as int,
      questionId: jsonSerialization['questionId'] as int,
      participantId: jsonSerialization['participantId'] as int,
      selectedOptionIndex: jsonSerialization['selectedOptionIndex'] as int,
      isCorrect: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isCorrect'],
      ),
      baseScore: jsonSerialization['baseScore'] as int,
      speedBonus: jsonSerialization['speedBonus'] as int,
      totalScore: jsonSerialization['totalScore'] as int,
      responseTimeMs: jsonSerialization['responseTimeMs'] as int,
      submittedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['submittedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int quizId;

  int roomId;

  int questionId;

  int participantId;

  int selectedOptionIndex;

  bool isCorrect;

  int baseScore;

  int speedBonus;

  int totalScore;

  int responseTimeMs;

  DateTime submittedAt;

  /// Returns a shallow copy of this [Answer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Answer copyWith({
    int? id,
    int? quizId,
    int? roomId,
    int? questionId,
    int? participantId,
    int? selectedOptionIndex,
    bool? isCorrect,
    int? baseScore,
    int? speedBonus,
    int? totalScore,
    int? responseTimeMs,
    DateTime? submittedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Answer',
      if (id != null) 'id': id,
      'quizId': quizId,
      'roomId': roomId,
      'questionId': questionId,
      'participantId': participantId,
      'selectedOptionIndex': selectedOptionIndex,
      'isCorrect': isCorrect,
      'baseScore': baseScore,
      'speedBonus': speedBonus,
      'totalScore': totalScore,
      'responseTimeMs': responseTimeMs,
      'submittedAt': submittedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Answer',
      if (id != null) 'id': id,
      'quizId': quizId,
      'roomId': roomId,
      'questionId': questionId,
      'participantId': participantId,
      'selectedOptionIndex': selectedOptionIndex,
      'isCorrect': isCorrect,
      'baseScore': baseScore,
      'speedBonus': speedBonus,
      'totalScore': totalScore,
      'responseTimeMs': responseTimeMs,
      'submittedAt': submittedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AnswerImpl extends Answer {
  _AnswerImpl({
    int? id,
    required int quizId,
    required int roomId,
    required int questionId,
    required int participantId,
    required int selectedOptionIndex,
    required bool isCorrect,
    required int baseScore,
    required int speedBonus,
    required int totalScore,
    required int responseTimeMs,
    required DateTime submittedAt,
  }) : super._(
         id: id,
         quizId: quizId,
         roomId: roomId,
         questionId: questionId,
         participantId: participantId,
         selectedOptionIndex: selectedOptionIndex,
         isCorrect: isCorrect,
         baseScore: baseScore,
         speedBonus: speedBonus,
         totalScore: totalScore,
         responseTimeMs: responseTimeMs,
         submittedAt: submittedAt,
       );

  /// Returns a shallow copy of this [Answer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Answer copyWith({
    Object? id = _Undefined,
    int? quizId,
    int? roomId,
    int? questionId,
    int? participantId,
    int? selectedOptionIndex,
    bool? isCorrect,
    int? baseScore,
    int? speedBonus,
    int? totalScore,
    int? responseTimeMs,
    DateTime? submittedAt,
  }) {
    return Answer(
      id: id is int? ? id : this.id,
      quizId: quizId ?? this.quizId,
      roomId: roomId ?? this.roomId,
      questionId: questionId ?? this.questionId,
      participantId: participantId ?? this.participantId,
      selectedOptionIndex: selectedOptionIndex ?? this.selectedOptionIndex,
      isCorrect: isCorrect ?? this.isCorrect,
      baseScore: baseScore ?? this.baseScore,
      speedBonus: speedBonus ?? this.speedBonus,
      totalScore: totalScore ?? this.totalScore,
      responseTimeMs: responseTimeMs ?? this.responseTimeMs,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }
}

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
import 'package:live_quiz_arena_client/src/protocol/protocol.dart' as _ioqkgtts;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class Question
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Question._({
    this.id,
    required this.quizId,
    required this.roomId,
    required this.orderIndex,
    required this.genre,
    required this.prompt,
    required this.options,
    required this.timeLimitSeconds,
    required this.points,
    required this.source,
    this.shownAt,
    this.endedAt,
  });

  factory Question({
    int? id,
    required int quizId,
    required int roomId,
    required int orderIndex,
    required String genre,
    required String prompt,
    required List<String> options,
    required int timeLimitSeconds,
    required int points,
    required String source,
    DateTime? shownAt,
    DateTime? endedAt,
  }) = _QuestionImpl;

  factory Question.fromJson(Map<String, dynamic> jsonSerialization) {
    return Question(
      id: jsonSerialization['id'] as int?,
      quizId: jsonSerialization['quizId'] as int,
      roomId: jsonSerialization['roomId'] as int,
      orderIndex: jsonSerialization['orderIndex'] as int,
      genre: jsonSerialization['genre'] as String,
      prompt: jsonSerialization['prompt'] as String,
      options: _ioqkgtts.Protocol().deserialize<List<String>>(
        jsonSerialization['options'],
      ),
      timeLimitSeconds: jsonSerialization['timeLimitSeconds'] as int,
      points: jsonSerialization['points'] as int,
      source: jsonSerialization['source'] as String,
      shownAt: jsonSerialization['shownAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['shownAt']),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int quizId;

  int roomId;

  int orderIndex;

  String genre;

  String prompt;

  List<String> options;

  int timeLimitSeconds;

  int points;

  String source;

  DateTime? shownAt;

  DateTime? endedAt;

  /// Returns a shallow copy of this [Question]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Question copyWith({
    int? id,
    int? quizId,
    int? roomId,
    int? orderIndex,
    String? genre,
    String? prompt,
    List<String>? options,
    int? timeLimitSeconds,
    int? points,
    String? source,
    DateTime? shownAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Question',
      if (id != null) 'id': id,
      'quizId': quizId,
      'roomId': roomId,
      'orderIndex': orderIndex,
      'genre': genre,
      'prompt': prompt,
      'options': options.toJson(),
      'timeLimitSeconds': timeLimitSeconds,
      'points': points,
      'source': source,
      if (shownAt != null) 'shownAt': shownAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Question',
      if (id != null) 'id': id,
      'quizId': quizId,
      'roomId': roomId,
      'orderIndex': orderIndex,
      'genre': genre,
      'prompt': prompt,
      'options': options.toJson(),
      'timeLimitSeconds': timeLimitSeconds,
      'points': points,
      'source': source,
      if (shownAt != null) 'shownAt': shownAt?.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _QuestionImpl extends Question {
  _QuestionImpl({
    int? id,
    required int quizId,
    required int roomId,
    required int orderIndex,
    required String genre,
    required String prompt,
    required List<String> options,
    required int timeLimitSeconds,
    required int points,
    required String source,
    DateTime? shownAt,
    DateTime? endedAt,
  }) : super._(
         id: id,
         quizId: quizId,
         roomId: roomId,
         orderIndex: orderIndex,
         genre: genre,
         prompt: prompt,
         options: options,
         timeLimitSeconds: timeLimitSeconds,
         points: points,
         source: source,
         shownAt: shownAt,
         endedAt: endedAt,
       );

  /// Returns a shallow copy of this [Question]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Question copyWith({
    Object? id = _Undefined,
    int? quizId,
    int? roomId,
    int? orderIndex,
    String? genre,
    String? prompt,
    List<String>? options,
    int? timeLimitSeconds,
    int? points,
    String? source,
    DateTime? shownAt = const _isc.$UndefinedDateTime(),
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  }) {
    return Question(
      id: id is int? ? id : this.id,
      quizId: quizId ?? this.quizId,
      roomId: roomId ?? this.roomId,
      orderIndex: orderIndex ?? this.orderIndex,
      genre: genre ?? this.genre,
      prompt: prompt ?? this.prompt,
      options: options ?? this.options.map((e0) => e0).toList(),
      timeLimitSeconds: timeLimitSeconds ?? this.timeLimitSeconds,
      points: points ?? this.points,
      source: source ?? this.source,
      shownAt: shownAt is _isc.UndefinedSentinel ? this.shownAt : shownAt,
      endedAt: endedAt is _isc.UndefinedSentinel ? this.endedAt : endedAt,
    );
  }
}

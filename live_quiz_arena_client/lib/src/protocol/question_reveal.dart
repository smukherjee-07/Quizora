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

abstract class QuestionReveal
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  QuestionReveal._({
    required this.questionId,
    required this.prompt,
    required this.options,
    required this.correctOptionIndex,
    this.explanation,
  });

  factory QuestionReveal({
    required int questionId,
    required String prompt,
    required List<String> options,
    required int correctOptionIndex,
    String? explanation,
  }) = _QuestionRevealImpl;

  factory QuestionReveal.fromJson(Map<String, dynamic> jsonSerialization) {
    return QuestionReveal(
      questionId: jsonSerialization['questionId'] as int,
      prompt: jsonSerialization['prompt'] as String,
      options: _ioqkgtts.Protocol().deserialize<List<String>>(
        jsonSerialization['options'],
      ),
      correctOptionIndex: jsonSerialization['correctOptionIndex'] as int,
      explanation: jsonSerialization['explanation'] as String?,
    );
  }

  int questionId;

  String prompt;

  List<String> options;

  int correctOptionIndex;

  String? explanation;

  /// Returns a shallow copy of this [QuestionReveal]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  QuestionReveal copyWith({
    int? questionId,
    String? prompt,
    List<String>? options,
    int? correctOptionIndex,
    String? explanation,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'QuestionReveal',
      'questionId': questionId,
      'prompt': prompt,
      'options': options.toJson(),
      'correctOptionIndex': correctOptionIndex,
      if (explanation != null) 'explanation': explanation,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'QuestionReveal',
      'questionId': questionId,
      'prompt': prompt,
      'options': options.toJson(),
      'correctOptionIndex': correctOptionIndex,
      if (explanation != null) 'explanation': explanation,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _QuestionRevealImpl extends QuestionReveal {
  _QuestionRevealImpl({
    required int questionId,
    required String prompt,
    required List<String> options,
    required int correctOptionIndex,
    String? explanation,
  }) : super._(
         questionId: questionId,
         prompt: prompt,
         options: options,
         correctOptionIndex: correctOptionIndex,
         explanation: explanation,
       );

  /// Returns a shallow copy of this [QuestionReveal]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  QuestionReveal copyWith({
    int? questionId,
    String? prompt,
    List<String>? options,
    int? correctOptionIndex,
    Object? explanation = _Undefined,
  }) {
    return QuestionReveal(
      questionId: questionId ?? this.questionId,
      prompt: prompt ?? this.prompt,
      options: options ?? this.options.map((e0) => e0).toList(),
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      explanation: explanation is String? ? explanation : this.explanation,
    );
  }
}

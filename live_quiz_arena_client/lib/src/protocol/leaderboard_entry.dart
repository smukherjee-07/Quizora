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

abstract class LeaderboardEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LeaderboardEntry._({
    required this.rank,
    required this.participantId,
    required this.displayName,
    required this.score,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.unanswered,
    required this.accuracyPercent,
    required this.averageResponseTimeMs,
    required this.totalResponseTimeMs,
    required this.speedBonus,
  });

  factory LeaderboardEntry({
    required int rank,
    required int participantId,
    required String displayName,
    required int score,
    required int correctAnswers,
    required int incorrectAnswers,
    required int unanswered,
    required double accuracyPercent,
    required int averageResponseTimeMs,
    required int totalResponseTimeMs,
    required int speedBonus,
  }) = _LeaderboardEntryImpl;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return LeaderboardEntry(
      rank: jsonSerialization['rank'] as int,
      participantId: jsonSerialization['participantId'] as int,
      displayName: jsonSerialization['displayName'] as String,
      score: jsonSerialization['score'] as int,
      correctAnswers: jsonSerialization['correctAnswers'] as int,
      incorrectAnswers: jsonSerialization['incorrectAnswers'] as int,
      unanswered: jsonSerialization['unanswered'] as int,
      accuracyPercent: (jsonSerialization['accuracyPercent'] as num).toDouble(),
      averageResponseTimeMs: jsonSerialization['averageResponseTimeMs'] as int,
      totalResponseTimeMs: jsonSerialization['totalResponseTimeMs'] as int,
      speedBonus: jsonSerialization['speedBonus'] as int,
    );
  }

  int rank;

  int participantId;

  String displayName;

  int score;

  int correctAnswers;

  int incorrectAnswers;

  int unanswered;

  double accuracyPercent;

  int averageResponseTimeMs;

  int totalResponseTimeMs;

  int speedBonus;

  /// Returns a shallow copy of this [LeaderboardEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LeaderboardEntry copyWith({
    int? rank,
    int? participantId,
    String? displayName,
    int? score,
    int? correctAnswers,
    int? incorrectAnswers,
    int? unanswered,
    double? accuracyPercent,
    int? averageResponseTimeMs,
    int? totalResponseTimeMs,
    int? speedBonus,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LeaderboardEntry',
      'rank': rank,
      'participantId': participantId,
      'displayName': displayName,
      'score': score,
      'correctAnswers': correctAnswers,
      'incorrectAnswers': incorrectAnswers,
      'unanswered': unanswered,
      'accuracyPercent': accuracyPercent,
      'averageResponseTimeMs': averageResponseTimeMs,
      'totalResponseTimeMs': totalResponseTimeMs,
      'speedBonus': speedBonus,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LeaderboardEntry',
      'rank': rank,
      'participantId': participantId,
      'displayName': displayName,
      'score': score,
      'correctAnswers': correctAnswers,
      'incorrectAnswers': incorrectAnswers,
      'unanswered': unanswered,
      'accuracyPercent': accuracyPercent,
      'averageResponseTimeMs': averageResponseTimeMs,
      'totalResponseTimeMs': totalResponseTimeMs,
      'speedBonus': speedBonus,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LeaderboardEntryImpl extends LeaderboardEntry {
  _LeaderboardEntryImpl({
    required int rank,
    required int participantId,
    required String displayName,
    required int score,
    required int correctAnswers,
    required int incorrectAnswers,
    required int unanswered,
    required double accuracyPercent,
    required int averageResponseTimeMs,
    required int totalResponseTimeMs,
    required int speedBonus,
  }) : super._(
         rank: rank,
         participantId: participantId,
         displayName: displayName,
         score: score,
         correctAnswers: correctAnswers,
         incorrectAnswers: incorrectAnswers,
         unanswered: unanswered,
         accuracyPercent: accuracyPercent,
         averageResponseTimeMs: averageResponseTimeMs,
         totalResponseTimeMs: totalResponseTimeMs,
         speedBonus: speedBonus,
       );

  /// Returns a shallow copy of this [LeaderboardEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LeaderboardEntry copyWith({
    int? rank,
    int? participantId,
    String? displayName,
    int? score,
    int? correctAnswers,
    int? incorrectAnswers,
    int? unanswered,
    double? accuracyPercent,
    int? averageResponseTimeMs,
    int? totalResponseTimeMs,
    int? speedBonus,
  }) {
    return LeaderboardEntry(
      rank: rank ?? this.rank,
      participantId: participantId ?? this.participantId,
      displayName: displayName ?? this.displayName,
      score: score ?? this.score,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      incorrectAnswers: incorrectAnswers ?? this.incorrectAnswers,
      unanswered: unanswered ?? this.unanswered,
      accuracyPercent: accuracyPercent ?? this.accuracyPercent,
      averageResponseTimeMs:
          averageResponseTimeMs ?? this.averageResponseTimeMs,
      totalResponseTimeMs: totalResponseTimeMs ?? this.totalResponseTimeMs,
      speedBonus: speedBonus ?? this.speedBonus,
    );
  }
}

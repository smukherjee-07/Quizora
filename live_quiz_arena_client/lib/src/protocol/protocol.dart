/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:live_quiz_arena_client/src/protocol/leaderboard_entry.dart'
    as _i9p91vat;
import 'package:live_quiz_arena_client/src/protocol/participant.dart'
    as _i3ey4dse;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'answer.dart' as _i6pk958y;
import 'leaderboard_entry.dart' as _ikawkn1p;
import 'participant.dart' as _ih83ei55;
import 'participant_quiz_progress.dart' as _ixtvjwb7;
import 'player_quiz_state.dart' as _i05seo0f;
import 'question.dart' as _in6mynjk;
import 'question_reveal.dart' as _in7ox0nm;
import 'quiz.dart' as _i06qty47;
import 'room.dart' as _ieflxecy;
import 'room_event.dart' as _iruib8ha;
export 'answer.dart';
export 'leaderboard_entry.dart';
export 'participant.dart';
export 'participant_quiz_progress.dart';
export 'player_quiz_state.dart';
export 'question.dart';
export 'question_reveal.dart';
export 'quiz.dart';
export 'room.dart';
export 'room_event.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_i6pk958y.Answer>,
          _isc.getType<_ikawkn1p.LeaderboardEntry>,
          _isc.getType<_ih83ei55.Participant>,
          _isc.getType<_ixtvjwb7.ParticipantQuizProgress>,
          _isc.getType<_i05seo0f.PlayerQuizState>,
          _isc.getType<_in6mynjk.Question>,
          _isc.getType<_in7ox0nm.QuestionReveal>,
          _isc.getType<_i06qty47.Quiz>,
          _isc.getType<_ieflxecy.Room>,
          _isc.getType<_iruib8ha.RoomEvent>,
          _isc.getType<_i6pk958y.Answer?>,
          _isc.getType<_ikawkn1p.LeaderboardEntry?>,
          _isc.getType<_ih83ei55.Participant?>,
          _isc.getType<_ixtvjwb7.ParticipantQuizProgress?>,
          _isc.getType<_i05seo0f.PlayerQuizState?>,
          _isc.getType<_in6mynjk.Question?>,
          _isc.getType<_in7ox0nm.QuestionReveal?>,
          _isc.getType<_i06qty47.Quiz?>,
          _isc.getType<_ieflxecy.Room?>,
          _isc.getType<_iruib8ha.RoomEvent?>,
          _isc.getType<List<String>>,
          _isc.getType<List<_i9p91vat.LeaderboardEntry>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_i3ey4dse.Participant>>,
        ],
        modules: const [],
        classNames: const [
          'Answer',
          'LeaderboardEntry',
          'Participant',
          'ParticipantQuizProgress',
          'PlayerQuizState',
          'Question',
          'QuestionReveal',
          'Quiz',
          'Room',
          'RoomEvent',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i6pk958y.Answer) {
      return _i6pk958y.Answer.fromJson(data) as T;
    }
    if (t == _ikawkn1p.LeaderboardEntry) {
      return _ikawkn1p.LeaderboardEntry.fromJson(data) as T;
    }
    if (t == _ih83ei55.Participant) {
      return _ih83ei55.Participant.fromJson(data) as T;
    }
    if (t == _ixtvjwb7.ParticipantQuizProgress) {
      return _ixtvjwb7.ParticipantQuizProgress.fromJson(data) as T;
    }
    if (t == _i05seo0f.PlayerQuizState) {
      return _i05seo0f.PlayerQuizState.fromJson(data) as T;
    }
    if (t == _in6mynjk.Question) {
      return _in6mynjk.Question.fromJson(data) as T;
    }
    if (t == _in7ox0nm.QuestionReveal) {
      return _in7ox0nm.QuestionReveal.fromJson(data) as T;
    }
    if (t == _i06qty47.Quiz) {
      return _i06qty47.Quiz.fromJson(data) as T;
    }
    if (t == _ieflxecy.Room) {
      return _ieflxecy.Room.fromJson(data) as T;
    }
    if (t == _iruib8ha.RoomEvent) {
      return _iruib8ha.RoomEvent.fromJson(data) as T;
    }
    if (t == _isc.getType<_i6pk958y.Answer?>()) {
      return (data != null ? _i6pk958y.Answer.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikawkn1p.LeaderboardEntry?>()) {
      return (data != null ? _ikawkn1p.LeaderboardEntry.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ih83ei55.Participant?>()) {
      return (data != null ? _ih83ei55.Participant.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixtvjwb7.ParticipantQuizProgress?>()) {
      return (data != null
              ? _ixtvjwb7.ParticipantQuizProgress.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i05seo0f.PlayerQuizState?>()) {
      return (data != null ? _i05seo0f.PlayerQuizState.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_in6mynjk.Question?>()) {
      return (data != null ? _in6mynjk.Question.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_in7ox0nm.QuestionReveal?>()) {
      return (data != null ? _in7ox0nm.QuestionReveal.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i06qty47.Quiz?>()) {
      return (data != null ? _i06qty47.Quiz.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ieflxecy.Room?>()) {
      return (data != null ? _ieflxecy.Room.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iruib8ha.RoomEvent?>()) {
      return (data != null ? _iruib8ha.RoomEvent.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i9p91vat.LeaderboardEntry>) {
      return (data as List)
              .map((e) => deserialize<_i9p91vat.LeaderboardEntry>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i3ey4dse.Participant>) {
      return (data as List)
              .map((e) => deserialize<_i3ey4dse.Participant>(e))
              .toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i6pk958y.Answer => 'Answer',
      _ikawkn1p.LeaderboardEntry => 'LeaderboardEntry',
      _ih83ei55.Participant => 'Participant',
      _ixtvjwb7.ParticipantQuizProgress => 'ParticipantQuizProgress',
      _i05seo0f.PlayerQuizState => 'PlayerQuizState',
      _in6mynjk.Question => 'Question',
      _in7ox0nm.QuestionReveal => 'QuestionReveal',
      _i06qty47.Quiz => 'Quiz',
      _ieflxecy.Room => 'Room',
      _iruib8ha.RoomEvent => 'RoomEvent',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'live_quiz_arena.',
        '',
      );
    }

    switch (data) {
      case _i6pk958y.Answer():
        return 'Answer';
      case _ikawkn1p.LeaderboardEntry():
        return 'LeaderboardEntry';
      case _ih83ei55.Participant():
        return 'Participant';
      case _ixtvjwb7.ParticipantQuizProgress():
        return 'ParticipantQuizProgress';
      case _i05seo0f.PlayerQuizState():
        return 'PlayerQuizState';
      case _in6mynjk.Question():
        return 'Question';
      case _in7ox0nm.QuestionReveal():
        return 'QuestionReveal';
      case _i06qty47.Quiz():
        return 'Quiz';
      case _ieflxecy.Room():
        return 'Room';
      case _iruib8ha.RoomEvent():
        return 'RoomEvent';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Answer') {
      return deserialize<_i6pk958y.Answer>(data['data']);
    }
    if (dataClassName == 'LeaderboardEntry') {
      return deserialize<_ikawkn1p.LeaderboardEntry>(data['data']);
    }
    if (dataClassName == 'Participant') {
      return deserialize<_ih83ei55.Participant>(data['data']);
    }
    if (dataClassName == 'ParticipantQuizProgress') {
      return deserialize<_ixtvjwb7.ParticipantQuizProgress>(data['data']);
    }
    if (dataClassName == 'PlayerQuizState') {
      return deserialize<_i05seo0f.PlayerQuizState>(data['data']);
    }
    if (dataClassName == 'Question') {
      return deserialize<_in6mynjk.Question>(data['data']);
    }
    if (dataClassName == 'QuestionReveal') {
      return deserialize<_in7ox0nm.QuestionReveal>(data['data']);
    }
    if (dataClassName == 'Quiz') {
      return deserialize<_i06qty47.Quiz>(data['data']);
    }
    if (dataClassName == 'Room') {
      return deserialize<_ieflxecy.Room>(data['data']);
    }
    if (dataClassName == 'RoomEvent') {
      return deserialize<_iruib8ha.RoomEvent>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'live_quiz_arena';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

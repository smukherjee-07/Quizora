import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

class AiQuestionDraft {
  final String prompt;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;

  const AiQuestionDraft({
    required this.prompt,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
  });
}

class AiQuestionService {
  static const List<String> _candidateModels = [
    'gemini-3.5-flash-lite',
    'gemini-flash-lite-latest',
    'gemini-flash-latest',
  ];
  static const int _maxContextLength = 300;
  static const int _maxRetriesPerModel = 1;
  static const Duration _retryBaseDelay = Duration(milliseconds: 600);
  static const Duration _connectionTimeout = Duration(seconds: 8);
  static const Duration _responseTimeout = Duration(seconds: 22);

  /// Hard wall-clock cap for all candidate models and retries combined so the
  /// server always returns (AI or fallback) comfortably inside the Flutter
  /// client's 60-second `connectionTimeout`.
  static const Duration _overallBudget = Duration(seconds: 45);
  static const Duration _minAttemptBudget = Duration(seconds: 2);

  final Random _random = Random.secure();

  Future<List<AiQuestionDraft>> generateQuestions({
    required int roomId,
    required String genre,
    int count = 5,
    String difficulty = 'medium',
    String? customContext,
  }) async {
    final apiKey = Platform.environment['GEMINI_API_KEY']?.trim() ?? '';
    if (apiKey.isEmpty) {
      _logDiagnostic(
        'GEMINI_API_KEY is not set; falling back to static bank (roomId=$roomId).',
      );
      return const [];
    }

    final safeCount = count.clamp(1, 15);
    final normalizedDifficulty = _normalizeDifficulty(difficulty);
    final cleanGenre = genre.trim();
    final cleanContext = _sanitizeContext(customContext);

    final timestampMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final nonce = _random.nextInt(1 << 20);
    final roomSeedLabel = 'room-$roomId-$timestampMs-$nonce';

    final promptText = _buildPrompt(
      roomSeedLabel: roomSeedLabel,
      genre: cleanGenre,
      count: safeCount,
      difficulty: normalizedDifficulty,
      customContext: cleanContext,
    );

    final requestBody = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': promptText},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.9,
        'responseMimeType': 'application/json',
      },
    });

    final budgetWatch = Stopwatch()..start();
    var budgetExhausted = false;

    for (final model in _candidateModels) {
      if (budgetExhausted) break;
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
      );

      for (var attempt = 0; attempt <= _maxRetriesPerModel; attempt++) {
        final remaining = _overallBudget - budgetWatch.elapsed;
        if (remaining <= _minAttemptBudget) {
          _logDiagnostic(
            'Overall Gemini budget (${_overallBudget.inSeconds}s) reached for roomId=$roomId genre="$cleanGenre"; stopping retries.',
          );
          budgetExhausted = true;
          break;
        }

        final attemptTimeout = remaining < _responseTimeout
            ? remaining
            : _responseTimeout;
        final connectTimeout = remaining < _connectionTimeout
            ? remaining
            : _connectionTimeout;

        final client = HttpClient()..connectionTimeout = connectTimeout;
        try {
          final request = await client.postUrl(uri);
          request.headers.contentType = ContentType.json;
          request.headers.set('x-goog-api-key', apiKey);
          request.write(requestBody);

          final response = await request.close().timeout(attemptTimeout);
          final body = await response.transform(utf8.decoder).join();

          if (response.statusCode == 200) {
            final drafts = _parseAndValidateResponse(body, safeCount);
            if (drafts.isNotEmpty) {
              return drafts;
            }
            _logDiagnostic(
              'Gemini model=$model returned 0 valid questions for roomId=$roomId genre="$cleanGenre"; trying next model.',
            );
            break;
          }

          final snippet = body.length > 300 ? body.substring(0, 300) : body;
          final isTransient =
              response.statusCode == 503 || response.statusCode == 429;

          _logDiagnostic(
            'Gemini HTTP ${response.statusCode} model=$model attempt=${attempt + 1} for roomId=$roomId genre="$cleanGenre" body=$snippet.',
          );

          if (isTransient && attempt < _maxRetriesPerModel) {
            final jitterMs = _random.nextInt(250);
            final delay =
                _retryBaseDelay * (attempt + 1) +
                Duration(milliseconds: jitterMs);
            final leftAfterAttempt = _overallBudget - budgetWatch.elapsed;
            if (leftAfterAttempt <= delay + _minAttemptBudget) {
              budgetExhausted = true;
              break;
            }
            await Future<void>.delayed(delay);
            continue;
          }
          break;
        } on TimeoutException {
          _logDiagnostic(
            'Gemini request timed out after ${attemptTimeout.inSeconds}s model=$model for roomId=$roomId.',
          );
          break;
        } on SocketException {
          _logDiagnostic(
            'Gemini network error (SocketException) model=$model for roomId=$roomId.',
          );
          break;
        } on HttpException {
          _logDiagnostic(
            'Gemini HTTP exception model=$model for roomId=$roomId.',
          );
          break;
        } on FormatException {
          _logDiagnostic(
            'Gemini JSON parse error model=$model for roomId=$roomId.',
          );
          break;
        } catch (e) {
          _logDiagnostic(
            'Gemini generation failed (${e.runtimeType}) model=$model for roomId=$roomId.',
          );
          break;
        } finally {
          client.close(force: true);
        }
      }
    }

    _logDiagnostic(
      'All Gemini candidate models exhausted for roomId=$roomId genre="$cleanGenre"; falling back to static bank.',
    );
    return const [];
  }

  String _normalizeDifficulty(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'easy' ||
        normalized == 'medium' ||
        normalized == 'hard') {
      return normalized;
    }
    return 'medium';
  }

  String? _sanitizeContext(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length <= _maxContextLength) return trimmed;
    return trimmed.substring(0, _maxContextLength);
  }

  String _buildPrompt({
    required String roomSeedLabel,
    required String genre,
    required int count,
    required String difficulty,
    required String? customContext,
  }) {
    final contextSection = customContext == null
        ? ''
        : '\nHost focus notes / extra context: "$customContext"\n'
              'Tailor the questions specifically to these focus notes while staying accurate and clear.';

    return '''
You are generating a fresh, varied set of trivia questions for a multiplayer live quiz room.
Randomization seed: $roomSeedLabel (pick surprising, diverse subtopics; avoid overused textbook defaults).

Requirements:
- Topic / genre: "$genre"
- Difficulty: "$difficulty"
- Number of questions: $count$contextSection
- If the topic or focus notes involve programming, software engineering, APIs, databases, or syntax, include concise, realistic technical or code-aware phrasing (single-line snippets when helpful).
- Each item must have:
  - "prompt": clear, unambiguous question text
  - "options": exactly 4 distinct, plausible answer choices (strings)
  - "correctOptionIndex": integer 0, 1, 2, or 3 matching the single correct option
  - "explanation": concise 1-sentence explanation of why the answer is correct
- Randomize which index (0-3) holds the correct answer across the set.
- Return ONLY a valid JSON array of objects (no markdown fences, no extra prose).
''';
  }

  List<AiQuestionDraft> _parseAndValidateResponse(String body, int maxCount) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) return const [];

    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) return const [];

    final first = candidates.first;
    if (first is! Map<String, dynamic>) return const [];

    final content = first['content'];
    if (content is! Map<String, dynamic>) return const [];

    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return const [];

    final firstPart = parts.first;
    if (firstPart is! Map<String, dynamic>) return const [];

    final rawText = (firstPart['text'] as String? ?? '')
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();
    if (rawText.isEmpty) return const [];

    final parsed = jsonDecode(rawText);
    if (parsed is! List) return const [];

    final drafts = <AiQuestionDraft>[];
    final seenPrompts = <String>{};

    for (final item in parsed) {
      if (drafts.length >= maxCount) break;
      if (item is! Map<String, dynamic>) continue;

      final rawPrompt = item['prompt'];
      final rawOpts = item['options'];
      final rawIndex = item['correctOptionIndex'];
      final rawExplanation = item['explanation'];

      if (rawPrompt is! String || rawOpts is! List || rawIndex is! int) {
        continue;
      }
      if (rawOpts.length != 4 || rawIndex < 0 || rawIndex > 3) {
        continue;
      }

      final prompt = rawPrompt.trim();
      if (prompt.isEmpty) continue;

      final promptKey = prompt.toLowerCase();
      if (seenPrompts.contains(promptKey)) continue;

      final options = <String>[];
      final seenOptions = <String>{};
      var validOptions = true;
      for (final opt in rawOpts) {
        if (opt is! String) {
          validOptions = false;
          break;
        }
        final trimmed = opt.trim();
        if (trimmed.isEmpty || !seenOptions.add(trimmed.toLowerCase())) {
          validOptions = false;
          break;
        }
        options.add(trimmed);
      }
      if (!validOptions || options.length != 4) continue;

      final explanation =
          (rawExplanation is String && rawExplanation.trim().isNotEmpty)
          ? rawExplanation.trim()
          : 'Generated by Gemini AI.';

      seenPrompts.add(promptKey);
      drafts.add(
        AiQuestionDraft(
          prompt: prompt,
          options: options,
          correctOptionIndex: rawIndex,
          explanation: explanation,
        ),
      );
    }

    return drafts;
  }

  void _logDiagnostic(String message) {
    stderr.writeln('[AiQuestionService] $message');
  }
}

import 'dart:math';

/// Immutable server-side question template used to seed a room's quiz.
class QuestionTemplate {
  const QuestionTemplate({
    required this.genre,
    required this.prompt,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
    this.timeLimitSeconds = 20,
    this.points = 100,
    this.source = 'static',
  });

  final String genre;
  final String prompt;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;
  final int timeLimitSeconds;
  final int points;
  final String source;
}

/// Static server-side question bank organized by genre.
///
/// Future AI-generated questions should also be produced strictly on the
/// server using environment-configured API keys and mapped into
/// [QuestionTemplate] instances — never in Flutter or committed to Git.
class QuestionBank {
  static const String genreScience = 'science';
  static const String genreTechnology = 'technology';
  static const String genreHistory = 'history';

  static const List<String> availableGenres = [
    genreScience,
    genreTechnology,
    genreHistory,
  ];

  static final Map<String, List<QuestionTemplate>> _bank = {
    genreScience: const [
      QuestionTemplate(
        genre: genreScience,
        prompt:
            'Which planet in our solar system has the most extensive ring system?',
        options: ['Jupiter', 'Saturn', 'Uranus', 'Neptune'],
        correctOptionIndex: 1,
        explanation:
            'Saturn is famous for its bright, extensive system of icy rings.',
      ),
      QuestionTemplate(
        genre: genreScience,
        prompt: 'What is the chemical symbol for gold?',
        options: ['Ag', 'Gd', 'Au', 'Go'],
        correctOptionIndex: 2,
        explanation: 'Au comes from the Latin word "aurum", meaning gold.',
      ),
      QuestionTemplate(
        genre: genreScience,
        prompt: 'Which powerhouse organelle produces most of a cell’s ATP?',
        options: ['Nucleus', 'Ribosome', 'Mitochondrion', 'Golgi apparatus'],
        correctOptionIndex: 2,
        explanation:
            'Mitochondria generate most cellular ATP through aerobic respiration.',
      ),
      QuestionTemplate(
        genre: genreScience,
        prompt: 'At sea level, at what temperature does pure water boil?',
        options: ['90 °C', '100 °C', '110 °C', '120 °C'],
        correctOptionIndex: 1,
        explanation:
            'Water boils at 100 °C (212 °F) at standard atmospheric pressure.',
      ),
      QuestionTemplate(
        genre: genreScience,
        prompt: 'Which gas makes up approximately 78% of Earth’s atmosphere?',
        options: ['Oxygen', 'Carbon dioxide', 'Argon', 'Nitrogen'],
        correctOptionIndex: 3,
        explanation: 'Dry air is roughly 78% nitrogen and 21% oxygen.',
      ),
    ],
    genreTechnology: const [
      QuestionTemplate(
        genre: genreTechnology,
        prompt: 'Which HTTP status code indicates a resource was not found?',
        options: ['200', '301', '404', '500'],
        correctOptionIndex: 2,
        explanation:
            'HTTP 404 Not Found indicates the server could not find the requested resource.',
      ),
      QuestionTemplate(
        genre: genreTechnology,
        prompt:
            'Which data structure follows the Last-In, First-Out (LIFO) principle?',
        options: ['Queue', 'Stack', 'Linked List', 'Hash Map'],
        correctOptionIndex: 1,
        explanation:
            'A stack pushes and pops elements from the top in LIFO order.',
      ),
      QuestionTemplate(
        genre: genreTechnology,
        prompt: 'What does "SQL" stand for?',
        options: [
          'Structured Query Language',
          'Simple Quick Logic',
          'Sequential Queue Layer',
          'System Query Link',
        ],
        correctOptionIndex: 0,
        explanation:
            'SQL stands for Structured Query Language, used with relational databases.',
      ),
      QuestionTemplate(
        genre: genreTechnology,
        prompt: 'Which protocol secures web traffic with encryption over HTTP?',
        options: ['FTP', 'SSH', 'TLS / HTTPS', 'SNMP'],
        correctOptionIndex: 2,
        explanation:
            'HTTPS layers HTTP over TLS to encrypt and authenticate web traffic.',
      ),
      QuestionTemplate(
        genre: genreTechnology,
        prompt:
            'In Git, which command creates and switches to a new branch in modern usage?',
        options: [
          'git branch -d name',
          'git switch -c name',
          'git merge name',
          'git stash name',
        ],
        correctOptionIndex: 1,
        explanation:
            'git switch -c creates a new branch and immediately switches HEAD to it.',
      ),
    ],
    genreHistory: const [
      QuestionTemplate(
        genre: genreHistory,
        prompt: 'In which year did the Apollo 11 Moon landing take place?',
        options: ['1965', '1969', '1972', '1975'],
        correctOptionIndex: 1,
        explanation:
            'Neil Armstrong and Buzz Aldrin landed on the Moon on July 20, 1969.',
      ),
      QuestionTemplate(
        genre: genreHistory,
        prompt:
            'Which ancient wonder was located in the city of Alexandria, Egypt?',
        options: [
          'Colossus of Rhodes',
          'Hanging Gardens',
          'Lighthouse of Alexandria',
          'Temple of Artemis',
        ],
        correctOptionIndex: 2,
        explanation:
            'The Lighthouse (Pharos) of Alexandria guided ships into the city’s harbor.',
      ),
      QuestionTemplate(
        genre: genreHistory,
        prompt:
            'Who invented the movable-type printing press in Europe around 1440?',
        options: [
          'Johannes Gutenberg',
          'Leonardo da Vinci',
          'Galileo Galilei',
          'Isaac Newton',
        ],
        correctOptionIndex: 0,
        explanation:
            'Johannes Gutenberg introduced movable-type printing in Mainz, Germany.',
      ),
      QuestionTemplate(
        genre: genreHistory,
        prompt: 'The Magna Carta was sealed in England in which year?',
        options: ['1066', '1215', '1492', '1607'],
        correctOptionIndex: 1,
        explanation:
            'King John sealed the Magna Carta at Runnymede in June 1215.',
      ),
      QuestionTemplate(
        genre: genreHistory,
        prompt:
            'Which trade network connected East Asia with the Mediterranean world?',
        options: ['Amber Road', 'Silk Road', 'Royal Road', 'Spice Canal'],
        correctOptionIndex: 1,
        explanation:
            'The Silk Road carried silk, spices, paper, and ideas across Eurasia.',
      ),
    ],
  };

  /// Normalizes a genre identifier for lookup.
  static String normalizeGenre(String rawGenre) {
    return rawGenre.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }

  /// Trims and validates a preset or custom genre label (2-60 chars).
  ///
  /// Presets are returned lowercase; custom topics keep their trimmed casing.
  static String validateAndFormatGenre(String rawGenre) {
    final cleaned = rawGenre.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.length < 2 || cleaned.length > 60) {
      throw ArgumentError('Genre must be between 2 and 60 characters.');
    }
    final normalized = cleaned.toLowerCase();
    return _bank.containsKey(normalized) ? normalized : cleaned;
  }

  /// Returns `true` if [genre] exists in the static question bank.
  static bool hasGenre(String genre) {
    return _bank.containsKey(normalizeGenre(genre));
  }

  /// Returns question templates for [genre], optionally capped at [limit].
  static List<QuestionTemplate> getQuestionsForGenre(
    String genre, {
    int? limit,
  }) {
    final normalized = normalizeGenre(genre);
    final questions = _bank[normalized];
    if (questions == null) {
      throw ArgumentError(
        'Unknown genre "$genre". Available genres: ${availableGenres.join(', ')}.',
      );
    }

    if (limit == null || limit >= questions.length) {
      return List<QuestionTemplate>.unmodifiable(questions);
    }
    if (limit < 1) {
      throw ArgumentError('Question count must be at least 1.');
    }

    return List<QuestionTemplate>.unmodifiable(questions.take(limit).toList());
  }

  /// Returns shuffled fallback questions for either a preset genre or a custom
  /// topic with no dedicated static bucket.
  static List<QuestionTemplate> getFallbackQuestions({
    required String genre,
    required int limit,
    int? seed,
  }) {
    if (limit < 1) {
      throw ArgumentError('Question count must be at least 1.');
    }

    final random = seed != null ? Random(seed) : Random.secure();
    final normalized = normalizeGenre(genre);
    final exactBucket = _bank[normalized];

    final pool = <QuestionTemplate>[];
    final seenPrompts = <String>{};

    void addShuffled(Iterable<QuestionTemplate> items) {
      final copy = List<QuestionTemplate>.from(items)..shuffle(random);
      for (final item in copy) {
        if (seenPrompts.add(item.prompt.toLowerCase())) {
          pool.add(item);
        }
      }
    }

    if (exactBucket != null) {
      addShuffled(exactBucket);
      if (pool.length < limit) {
        for (final entry in _bank.entries) {
          if (entry.key == normalized) continue;
          addShuffled(entry.value);
        }
      }
    } else {
      addShuffled(_bank.values.expand((list) => list));
    }

    return List<QuestionTemplate>.unmodifiable(
      pool.take(limit).toList(),
    );
  }
}

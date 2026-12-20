import 'lesson.dart';

/// Satu soal pilihan ganda. [correctIndex] adalah indeks (0-based) pada
/// [options] yang benar, dan setiap soal menyertakan penjelasan + sumber.
class QuizQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final LessonSource source;

  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.source,
  });

  bool isCorrect(int index) => index == correctIndex;
}

/// Kuis untuk satu materi.
class Quiz {
  final String lessonId;
  final List<QuizQuestion> questions;

  const Quiz({required this.lessonId, required this.questions});

  int get total => questions.length;
}

/// Ringkasan hasil satu percobaan kuis.
class QuizResult {
  final String lessonId;
  final int correct;
  final int total;
  final int score;
  final int xpEarned;
  final int bestScore;
  final int streak;
  final DateTime completedAt;

  const QuizResult({
    required this.lessonId,
    required this.correct,
    required this.total,
    required this.score,
    required this.xpEarned,
    required this.bestScore,
    required this.streak,
    required this.completedAt,
  });

  bool get isPerfect => total > 0 && correct == total;
}

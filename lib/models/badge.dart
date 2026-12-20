import 'package:material_ui/material_ui.dart';

/// Data yang dipakai untuk menentukan badge yang sudah terbuka.
class GamificationStats {
  final int completedLessons;
  final int quizCompleted;
  final int perfectQuizzes;
  final int xp;
  final int streak;

  const GamificationStats({
    required this.completedLessons,
    required this.quizCompleted,
    required this.perfectQuizzes,
    required this.xp,
    required this.streak,
  });
}

enum BadgeCriterion {
  firstLesson,
  fiveLessons,
  allLessons,
  firstQuiz,
  fiveQuizzes,
  perfectQuiz,
  xp100,
  xp500,
  streak3,
  streak7,
}

class OcinBadge {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final BadgeCriterion criterion;

  const OcinBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.criterion,
  });

  bool isUnlocked(GamificationStats stats) => switch (criterion) {
    BadgeCriterion.firstLesson => stats.completedLessons >= 1,
    BadgeCriterion.fiveLessons => stats.completedLessons >= 5,
    BadgeCriterion.allLessons => stats.completedLessons >= 10,
    BadgeCriterion.firstQuiz => stats.quizCompleted >= 1,
    BadgeCriterion.fiveQuizzes => stats.quizCompleted >= 5,
    BadgeCriterion.perfectQuiz => stats.perfectQuizzes >= 1,
    BadgeCriterion.xp100 => stats.xp >= 100,
    BadgeCriterion.xp500 => stats.xp >= 500,
    BadgeCriterion.streak3 => stats.streak >= 3,
    BadgeCriterion.streak7 => stats.streak >= 7,
  };
}

/// Tingkat pengguna berdasarkan total XP kuis.
class LevelTier {
  final int xpRequired;
  final String title;
  final IconData icon;
  final Color color;

  const LevelTier({
    required this.xpRequired,
    required this.title,
    required this.icon,
    required this.color,
  });
}

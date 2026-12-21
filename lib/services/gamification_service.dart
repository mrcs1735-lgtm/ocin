import 'package:material_ui/material_ui.dart';

import '../models/badge.dart';
import '../services/preferences_service.dart';

/// Aturan level dan badge. Semua dihitung dari data yang sudah tersimpan di
/// [PreferencesService], jadi tidak perlu state tambahan.
class GamificationService {
  static const badges = <OcinBadge>[
    OcinBadge(
      id: 'firstLesson',
      title: 'Langkah Pertama',
      description: 'Tandai 1 materi selesai.',
      icon: Icons.rocket_launch,
      color: Color(0xFF4CC9F0),
      criterion: BadgeCriterion.firstLesson,
    ),
    OcinBadge(
      id: 'fiveLessons',
      title: 'Pelajar Rajin',
      description: 'Selesaikan 5 materi.',
      icon: Icons.menu_book,
      color: Color(0xFF7C6CF0),
      criterion: BadgeCriterion.fiveLessons,
    ),
    OcinBadge(
      id: 'allLessons',
      title: 'Semua Materi',
      description: 'Selesaikan seluruh 10 materi.',
      icon: Icons.school,
      color: Color(0xFFFFD166),
      criterion: BadgeCriterion.allLessons,
    ),
    OcinBadge(
      id: 'firstQuiz',
      title: 'Uji Coba Pertama',
      description: 'Selesaikan 1 kuis.',
      icon: Icons.quiz,
      color: Color(0xFFB9A5FF),
      criterion: BadgeCriterion.firstQuiz,
    ),
    OcinBadge(
      id: 'fiveQuizzes',
      title: 'Ahli Kuis',
      description: 'Kerjakan 5 kuis berbeda.',
      icon: Icons.emoji_events,
      color: Color(0xFFFFD166),
      criterion: BadgeCriterion.fiveQuizzes,
    ),
    OcinBadge(
      id: 'perfectQuiz',
      title: 'Sempurna!',
      description: 'Dapatkan 100% di satu kuis.',
      icon: Icons.verified,
      color: Color(0xFF4CC9F0),
      criterion: BadgeCriterion.perfectQuiz,
    ),
    OcinBadge(
      id: 'xp100',
      title: 'Seratus XP',
      description: 'Kumpulkan 100 XP.',
      icon: Icons.stars,
      color: Color(0xFFB9A5FF),
      criterion: BadgeCriterion.xp100,
    ),
    OcinBadge(
      id: 'xp500',
      title: 'Petualangan Panjang',
      description: 'Kumpulkan 500 XP.',
      icon: Icons.stars,
      color: Color(0xFF7C6CF0),
      criterion: BadgeCriterion.xp500,
    ),
    OcinBadge(
      id: 'streak3',
      title: 'Tiga Hari Beruntun',
      description: 'Kerjakan kuis 3 hari berturut-turut.',
      icon: Icons.whatshot,
      color: Color(0xFFFF8FA8),
      criterion: BadgeCriterion.streak3,
    ),
    OcinBadge(
      id: 'streak7',
      title: 'Sepekan Konsisten',
      description: 'Kerjakan kuis 7 hari berturut-turut.',
      icon: Icons.calendar_month,
      color: Color(0xFFFFD166),
      criterion: BadgeCriterion.streak7,
    ),
  ];

  static const tiers = <LevelTier>[
    LevelTier(
      xpRequired: 0,
      title: 'Bintang Kecil',
      icon: Icons.auto_awesome,
      color: Color(0xFFB9A5FF),
    ),
    LevelTier(
      xpRequired: 60,
      title: 'Pengintai Langit',
      icon: Icons.explore,
      color: Color(0xFF4CC9F0),
    ),
    LevelTier(
      xpRequired: 150,
      title: 'Penjelajah Bulan',
      icon: Icons.rocket_launch,
      color: Color(0xFF7C6CF0),
    ),
    LevelTier(
      xpRequired: 300,
      title: 'Navigator Tata Surya',
      icon: Icons.public,
      color: Color(0xFFFFD166),
    ),
    LevelTier(
      xpRequired: 500,
      title: 'Pemburu Bintang',
      icon: Icons.star,
      color: Color(0xFFFF8FA8),
    ),
    LevelTier(
      xpRequired: 800,
      title: 'Kapten Galaksi',
      icon: Icons.emoji_events,
      color: Color(0xFF4CC9F0),
    ),
    LevelTier(
      xpRequired: 1200,
      title: 'Ahli Alam Semesta',
      icon: Icons.verified,
      color: Color(0xFFB9A5FF),
    ),
    LevelTier(
      xpRequired: 1800,
      title: 'Legenda Ocin',
      icon: Icons.whatshot,
      color: Color(0xFFFFD166),
    ),
  ];

  static GamificationStats statsFrom(PreferencesService prefs) =>
      GamificationStats(
        completedLessons: prefs.completedLessonCount,
        quizCompleted: prefs.quizCompletedCount,
        perfectQuizzes: prefs.perfectQuizCount,
        xp: prefs.quizXp,
        streak: prefs.quizStreak,
      );

  static Set<String> unlockedIds(PreferencesService prefs) {
    final stats = statsFrom(prefs);
    return badges
        .where((badge) => badge.isUnlocked(stats))
        .map((badge) => badge.id)
        .toSet();
  }

  static List<OcinBadge> newlyUnlocked(
    PreferencesService prefs,
    Set<String> before,
  ) {
    final now = unlockedIds(prefs);
    return badges
        .where((badge) => now.contains(badge.id) && !before.contains(badge.id))
        .toList();
  }

  static LevelTier tierForXp(int xp) {
    var tier = tiers.first;
    for (final candidate in tiers) {
      if (xp >= candidate.xpRequired) tier = candidate;
    }
    return tier;
  }

  static int levelForXp(int xp) => tiers.indexOf(tierForXp(xp)) + 1;

  static LevelTier? nextTier(int xp) {
    for (final tier in tiers) {
      if (tier.xpRequired > xp) return tier;
    }
    return null;
  }

  static int xpToNext(int xp) {
    final next = nextTier(xp);
    return next == null ? 0 : next.xpRequired - xp;
  }

  static double progressToNext(int xp) {
    final current = tierForXp(xp);
    final next = nextTier(xp);
    if (next == null) return 1.0;
    final span = next.xpRequired - current.xpRequired;
    if (span <= 0) return 1.0;
    return ((xp - current.xpRequired) / span).clamp(0.0, 1.0).toDouble();
  }
}

/// Divisi nama level akun yang tampil di beranda & sidebar.
enum SpaceDivision { astrion, cosmera, astrovex }

extension SpaceDivisionLabel on SpaceDivision {
  String get label => switch (this) {
    SpaceDivision.astrion => 'Astrion',
    SpaceDivision.cosmera => 'Cosmera',
    SpaceDivision.astrovex => 'Astrovex',
  };
}

SpaceDivision divisionForLevel(int level) {
  if (level <= 2) return SpaceDivision.astrion;
  if (level <= 5) return SpaceDivision.cosmera;
  return SpaceDivision.astrovex;
}

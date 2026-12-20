import 'package:material_ui/material_ui.dart';

import '../data/lessons.dart';
import '../models/lesson.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';

class LessonsScreen extends StatelessWidget {
  final PreferencesService prefs;
  final void Function(Lesson lesson) onOpenLesson;
  final VoidCallback onPremium;

  const LessonsScreen({
    super.key,
    required this.prefs,
    required this.onOpenLesson,
    required this.onPremium,
  });

  List<Lesson> _byLevel(Level level) =>
      lessons.where((l) => l.level == level).toList();

  @override
  Widget build(BuildContext context) {
    final groups = [
      LevelGroup(
        name: 'Astrion',
        subtitle: 'Level Pemula',
        emoji: '🌟',
        description: 'Dasar-dasar astronomi untuk memulai petualanganmu.',
        color: const Color(0xFF4CC9F0),
        level: Level.pemula,
        lessons: _byLevel(Level.pemula),
      ),
      LevelGroup(
        name: 'Cosmera',
        subtitle: 'Level Menengah',
        emoji: '🪐',
        description: 'Pahami hukum, struktur, dan cara kerja alam semesta.',
        color: const Color(0xFFB9A5FF),
        level: Level.menengah,
        lessons: _byLevel(Level.menengah),
      ),
      LevelGroup(
        name: 'Astrovex',
        subtitle: 'Level Lanjut',
        emoji: '🌌',
        description: 'Masuk ke fisika mendalam dan misteri kosmos modern.',
        color: const Color(0xFFFFD166),
        level: Level.lanjutan,
        lessons: _byLevel(Level.lanjutan),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Text('Learn', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 6),
            Text(
              'Pilih level belajarmu. Mulai dari Astrion, lalu naik ke Cosmera dan Astrovex.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            ...groups.map(
              (g) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _LevelCard(
                  group: g,
                  prefs: prefs,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LevelLessonsScreen(
                        group: g,
                        prefs: prefs,
                        onOpenLesson: onOpenLesson,
                        onPremium: onPremium,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LevelGroup {
  final String name;
  final String subtitle;
  final String emoji;
  final String description;
  final Color color;
  final Level level;
  final List<Lesson> lessons;
  const LevelGroup({
    required this.name,
    required this.subtitle,
    required this.emoji,
    required this.description,
    required this.color,
    required this.level,
    required this.lessons,
  });
}

class _LevelCard extends StatelessWidget {
  final LevelGroup group;
  final PreferencesService prefs;
  final VoidCallback onTap;

  const _LevelCard({
    required this.group,
    required this.prefs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final done = group.lessons
        .where((l) => prefs.isLessonCompleted(l.id))
        .length;
    final total = group.lessons.length;
    final progress = total == 0 ? 0.0 : done / total;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [group.color.withValues(alpha: 0.22), OcinColors.surface],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: group.color.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: group.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    group.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        group.subtitle,
                        style: TextStyle(
                          color: group.color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: group.color),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              group.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: OcinColors.line,
                      valueColor: AlwaysStoppedAnimation<Color>(group.color),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$done/$total',
                  style: const TextStyle(
                    color: OcinColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LevelLessonsScreen extends StatelessWidget {
  final LevelGroup group;
  final PreferencesService prefs;
  final void Function(Lesson lesson) onOpenLesson;
  final VoidCallback onPremium;

  const LevelLessonsScreen({
    super.key,
    required this.group,
    required this.prefs,
    required this.onOpenLesson,
    required this.onPremium,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            group.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          ...group.lessons.asMap().entries.map((entry) {
            final i = entry.key + 1;
            final lesson = entry.value;
            final done = prefs.isLessonCompleted(lesson.id);
            final locked = lesson.premium && !prefs.isPremium;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () {
                  if (locked) {
                    onPremium();
                    return;
                  }
                  onOpenLesson(lesson);
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: OcinColors.surface.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: OcinColors.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: group.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          done ? '✅' : '$i',
                          style: TextStyle(
                            fontSize: done ? 18 : 14,
                            fontWeight: FontWeight.w800,
                            color: group.color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lesson.title,
                              style: const TextStyle(
                                color: OcinColors.ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              lesson.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: OcinColors.muted,
                                fontSize: 11.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        locked
                            ? Icons.lock_rounded
                            : Icons.chevron_right_rounded,
                        color: locked ? OcinColors.amber : OcinColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/lessons.dart';
import '../models/lesson.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/ocin_sidebar.dart';

class LessonsScreen extends StatelessWidget {
  final PreferencesService prefs;
  final VoidCallback onOpenMenu;
  final void Function(Lesson lesson) onOpenLesson;
  final VoidCallback onPremium;

  const LessonsScreen({
    super.key,
    required this.prefs,
    required this.onOpenMenu,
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
        emoji: '🚀',
        description: 'Dasar-dasar astronomi untuk memulai petualanganmu.',
        color: OcinColors.amber,
        level: Level.pemula,
        lessons: _byLevel(Level.pemula),
      ),
      LevelGroup(
        name: 'Cosmera',
        subtitle: 'Level Menengah',
        emoji: '🪐',
        description: 'Pahami hukum, struktur, dan cara kerja alam semesta.',
        color: OcinColors.peach,
        level: Level.menengah,
        lessons: _byLevel(Level.menengah),
      ),
      LevelGroup(
        name: 'Astrovex',
        subtitle: 'Level Lanjut',
        emoji: '🌌',
        description: 'Masuk ke fisika mendalam dan misteri kosmos modern.',
        color: OcinColors.mint,
        level: Level.lanjutan,
        lessons: _byLevel(Level.lanjutan),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                SidebarMenuButton(
                  key: const Key('open-sidebar-learn'),
                  onTap: onOpenMenu,
                ),
                const SizedBox(width: 6),
                Text('Learn', style: Theme.of(context).textTheme.displaySmall),
              ],
            ),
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
    final doneCount = group.lessons
        .where((l) => prefs.isLessonCompleted(l.id))
        .length;

    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _PathHeader(group: group, doneCount: doneCount),
          const SizedBox(height: 18),
          ...List.generate(group.lessons.length, (i) {
            final lesson = group.lessons[i];
            final done = prefs.isLessonCompleted(lesson.id);
            final locked = lesson.premium && !prefs.isPremium;
            final isLast = i == group.lessons.length - 1;
            final isLeft = i.isEven;
            return _PathNode(
              index: i + 1,
              lesson: lesson,
              done: done,
              locked: locked,
              isLast: isLast,
              alignLeft: isLeft,
              color: group.color,
              onTap: () {
                if (locked) {
                  onPremium();
                  return;
                }
                onOpenLesson(lesson);
              },
            );
          }),
        ],
      ),
    );
  }
}

class _PathHeader extends StatelessWidget {
  final LevelGroup group;
  final int doneCount;
  const _PathHeader({required this.group, required this.doneCount});

  @override
  Widget build(BuildContext context) {
    final total = group.lessons.length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OcinColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: group.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: group.color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(group.emoji, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.subtitle,
                  style: TextStyle(
                    color: group.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  group.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '$doneCount/$total materi selesai',
                  style: const TextStyle(
                    color: OcinColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PathNode extends StatelessWidget {
  final int index;
  final Lesson lesson;
  final bool done;
  final bool locked;
  final bool isLast;
  final bool alignLeft;
  final Color color;
  final VoidCallback onTap;

  const _PathNode({
    required this.index,
    required this.lesson,
    required this.done,
    required this.locked,
    required this.isLast,
    required this.alignLeft,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final nodeColor = done
        ? color
        : (locked ? OcinColors.line : color.withValues(alpha: 0.75));

    final card = _LessonPathCard(
      lesson: lesson,
      done: done,
      locked: locked,
      color: color,
      index: index,
      onTap: onTap,
    );

    final node = Column(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color.withValues(alpha: 0.22) : OcinColors.surface,
            border: Border.all(color: nodeColor, width: 2.5),
            boxShadow: done
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: locked
              ? const Icon(
                  Icons.lock_rounded,
                  size: 20,
                  color: OcinColors.muted,
                )
              : done
              ? Icon(Icons.check_rounded, size: 22, color: color)
              : Text(
                  '$index',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
        ),
        if (!isLast)
          Container(
            width: 4,
            height: 56,
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: done ? color.withValues(alpha: 0.6) : OcinColors.line,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (alignLeft) ...[
            Expanded(child: card),
            const SizedBox(width: 12),
            SizedBox(width: 56, child: node),
            const Expanded(child: SizedBox()),
          ] else ...[
            const Expanded(child: SizedBox()),
            SizedBox(width: 56, child: node),
            const SizedBox(width: 12),
            Expanded(child: card),
          ],
        ],
      ),
    );
  }
}

class _LessonPathCard extends StatelessWidget {
  final Lesson lesson;
  final bool done;
  final bool locked;
  final Color color;
  final int index;
  final VoidCallback onTap;

  const _LessonPathCard({
    required this.lesson,
    required this.done,
    required this.locked,
    required this.color,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(top: 2),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: OcinColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: done ? color.withValues(alpha: 0.55) : OcinColors.line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(lesson.emoji, style: const TextStyle(fontSize: 20)),
                const Spacer(),
                if (locked)
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: OcinColors.amber,
                  )
                else if (done)
                  Icon(Icons.check_circle_rounded, size: 16, color: color)
                else
                  Icon(
                    Icons.play_circle_outline_rounded,
                    size: 16,
                    color: color.withValues(alpha: 0.9),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              lesson.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: OcinColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Materi $index',
              style: TextStyle(
                color: color.withValues(alpha: 0.9),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

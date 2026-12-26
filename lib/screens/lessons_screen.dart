import 'package:material_ui/material_ui.dart';

import '../data/lessons.dart';
import '../models/lesson.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/observatory.dart';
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
        description: 'Dasar-dasar astronomi untuk memulai petualanganmu.',
        color: OcinColors.amber,
        level: Level.pemula,
        lessons: _byLevel(Level.pemula),
      ),
      LevelGroup(
        name: 'Cosmera',
        subtitle: 'Level Menengah',
        description: 'Pahami hukum, struktur, dan cara kerja alam semesta.',
        color: OcinColors.peach,
        level: Level.menengah,
        lessons: _byLevel(Level.menengah),
      ),
      LevelGroup(
        name: 'Astrovex',
        subtitle: 'Level Lanjut',
        description: 'Masuk ke fisika mendalam dan misteri kosmos modern.',
        color: OcinColors.mint,
        level: Level.lanjutan,
        lessons: _byLevel(Level.lanjutan),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObservatoryHeader(
                leading: SidebarMenuButton(
                  key: const Key('open-sidebar-learn'),
                  onTap: onOpenMenu,
                ),
                kicker: 'JENDELA 01 · FAJAR',
                title: 'Learn',
                subtitle: 'Pilih level belajarmu. Mulai dari Astrion, lalu naik ke Cosmera dan Astrovex.',
                mood: SkyMood.dawn,
              ),
              const SizedBox(height: 14),
              const OcinGuide(
                message: 'Pilih satu deck. Jalur misi dan jurnal belajarnya sudah aku siapkan!',
                icon: Icons.menu_book_rounded,
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const HudLabel('PILIH DECK', fontSize: 9.5),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const HudLabel('3 DECK', fontSize: 9.5),
                ],
              ),
              const SizedBox(height: 16),
              ...groups.map(
                (g) => Padding(
                  padding: const EdgeInsets.only(bottom: 20),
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
      ),
    );
  }
}

class LevelGroup {
  final String name;
  final String subtitle;
  final String description;
  final Color color;
  final Level level;
  final List<Lesson> lessons;

  const LevelGroup({
    required this.name,
    required this.subtitle,
    required this.description,
    required this.color,
    required this.level,
    required this.lessons,
  });

  SkyMood get mood => switch (level) {
    Level.pemula => SkyMood.dawn,
    Level.menengah => SkyMood.nebula,
    Level.lanjutan => SkyMood.deep,
  };

  IconData get icon => switch (level) {
    Level.pemula => Icons.rocket_launch_rounded,
    Level.menengah => Icons.public_rounded,
    Level.lanjutan => Icons.auto_awesome_rounded,
  };

  String get deckNumber => switch (level) {
    Level.pemula => '01',
    Level.menengah => '02',
    Level.lanjutan => '03',
  };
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
    final status = done == 0 ? 'BARU' : (done >= total ? 'SELESAI' : 'AKTIF');
    final footer = done == 0
        ? 'Ketuk untuk membuka jalur misi'
        : (done >= total
              ? 'Semua misi di deck ini selesai'
              : 'Lanjutkan perjalananmu di deck ini');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GlassPanel(
          blur: true,
          radius: 26,
          tint: group.color,
          borderColor: group.color.withValues(alpha: 0.34),
          hudCorners: true,
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: group.color.withValues(alpha: 0.18),
                      border: Border.all(
                        color: group.color.withValues(alpha: 0.62),
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: group.color.withValues(alpha: 0.28),
                          blurRadius: 18,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Icon(group.icon, color: group.color, size: 26),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HudLabel(
                          'DECK ${group.deckNumber} · ${group.subtitle.toUpperCase()}',
                          color: group.color,
                          fontSize: 8.8,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          group.name,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontSize: 24, height: 1.05),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlowRing(
                    progress: progress,
                    size: 58,
                    strokeWidth: 5,
                    color: group.color,
                    child: Text(
                      '$done/$total',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: OcinColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                group.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  color: OcinColors.ink.withValues(alpha: 0.82),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      footer,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: OcinColors.muted.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StampLabel(label: status, color: group.color),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: -8,
          left: 26,
          child: Transform.rotate(
            angle: group.level.index.isEven ? -0.06 : 0.06,
            child: WashiTape(width: 52, color: group.color),
          ),
        ),
      ],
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
    final total = group.lessons.length;
    final guideMessage = doneCount == 0
        ? 'Ikuti jejak dari misi pertama. Aku temani sampai misi terakhir!'
        : (doneCount >= total
              ? 'Semua misi deck ini selesai. Hebat sekali!'
              : 'Kamu sudah $doneCount misi. Lanjutkan, bintang berikutnya menanti!');

    return Scaffold(
      backgroundColor: OcinColors.navy,
      appBar: AppBar(title: Text(group.name)),
      body: ObservatoryBackdrop(
        mood: group.mood,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
          children: [
            _PathHeader(group: group, doneCount: doneCount),
            const SizedBox(height: 14),
            OcinGuide(
              message: guideMessage,
              icon: Icons.route_rounded,
              accent: group.color,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const HudLabel('JALUR MISI', fontSize: 9.5),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                const SizedBox(width: 8),
                HudLabel('$total MISI', fontSize: 9.5),
              ],
            ),
            const SizedBox(height: 20),
            ...List.generate(total, (i) {
              final lesson = group.lessons[i];
              final done = prefs.isLessonCompleted(lesson.id);
              final locked = lesson.premium && !prefs.isPremium;
              final isLast = i == total - 1;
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
    final progress = total == 0 ? 0.0 : doneCount / total;
    return GlassPanel(
      blur: true,
      radius: 24,
      tint: group.color,
      borderColor: group.color.withValues(alpha: 0.34),
      hudCorners: true,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HudLabel(
                  'JURNAL EKSPEDISI · ${group.subtitle.toUpperCase()}',
                  color: group.color,
                  fontSize: 8.8,
                ),
                const SizedBox(height: 6),
                Text(
                  group.description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: OcinColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$doneCount dari $total materi selesai',
                  style: const TextStyle(
                    fontSize: 11,
                    color: OcinColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GlowRing(
            progress: progress,
            size: 76,
            strokeWidth: 6,
            color: group.color,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(group.icon, size: 14, color: group.color),
                const SizedBox(height: 2),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: OcinColors.ink,
                    height: 1.0,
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
      alignLeft: alignLeft,
      onTap: onTap,
    );

    final node = Column(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: done
                ? LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.42),
                      color.withValues(alpha: 0.14),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: done ? null : OcinColors.surface.withValues(alpha: 0.86),
            border: Border.all(color: nodeColor, width: 2.2),
            boxShadow: [
              if (done || !locked)
                BoxShadow(
                  color: color.withValues(alpha: done ? 0.45 : 0.16),
                  blurRadius: done ? 16 : 10,
                  spreadRadius: done ? 1 : 0,
                ),
            ],
          ),
          alignment: Alignment.center,
          child: locked
              ? const Icon(
                  Icons.lock_rounded,
                  size: 19,
                  color: OcinColors.muted,
                )
              : done
              ? Icon(Icons.check_rounded, size: 22, color: color)
              : Text(
                  '$index',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
        ),
        if (!isLast)
          Container(
            width: 3,
            height: 54,
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  done
                      ? color.withValues(alpha: 0.75)
                      : color.withValues(alpha: 0.22),
                  color.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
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
  final bool alignLeft;
  final VoidCallback onTap;

  const _LessonPathCard({
    required this.lesson,
    required this.done,
    required this.locked,
    required this.color,
    required this.index,
    required this.alignLeft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = locked
        ? OcinColors.paperMuted.withValues(alpha: 0.65)
        : OcinColors.paperInk;
    final accentColor = locked ? OcinColors.paperMuted : color;

    return JournalCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      radius: 16,
      showTape: true,
      tapeLeft: alignLeft,
      tapeTilt: alignLeft ? -0.08 : 0.08,
      tapeWidth: 38,
      tapeColor: color,
      borderColor: done ? color.withValues(alpha: 0.65) : OcinColors.paperLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: locked ? 0.09 : 0.18),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: color.withValues(alpha: locked ? 0.18 : 0.36),
                  ),
                ),
                child: Text(lesson.emoji, style: const TextStyle(fontSize: 15)),
              ),
              const Spacer(),
              if (locked)
                Icon(
                  Icons.lock_outline_rounded,
                  size: 15,
                  color: OcinColors.paperMuted.withValues(alpha: 0.7),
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
            style: TextStyle(
              color: titleColor,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'MISI ${index.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontFamily: 'Fredoka',
              color: accentColor,
              fontSize: 8.8,
              letterSpacing: 1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

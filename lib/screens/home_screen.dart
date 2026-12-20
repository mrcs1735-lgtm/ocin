import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/fun_facts.dart';
import '../data/lessons.dart';
import '../data/sky_events.dart';
import '../models/lesson.dart';
import '../services/gamification_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/mascot.dart';

class HomeScreen extends StatelessWidget {
  final PreferencesService prefs;
  final void Function(Lesson lesson) onOpenLesson;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenAchievements;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenDailyQuest;
  final VoidCallback onOpenProfile;

  const HomeScreen({
    super.key,
    required this.prefs,
    required this.onOpenLesson,
    required this.onOpenChat,
    required this.onOpenNotifications,
    required this.onOpenAchievements,
    required this.onOpenShop,
    required this.onOpenDailyQuest,
    required this.onOpenProfile,
  });

  Lesson? get _lastLesson {
    final id = prefs.lastLessonId;
    if (id == null) return null;
    for (final lesson in lessons) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final last = _lastLesson;
    final next = last ?? lessons.first;
    final total = lessons.length;
    final done = prefs.completedLessonCount.clamp(0, total);
    final progress = total == 0 ? 0.0 : done / total;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(
                name: prefs.userName,
                levelLabel:
                    'Lv ${GamificationService.levelForXp(prefs.quizXp)}.${divisionForLevel(GamificationService.levelForXp(prefs.quizXp)).label}',
                photoPath: prefs.profilePhotoPath,
                stars: prefs.quizXp,
                onProfile: onOpenProfile,
                onNotifications: onOpenNotifications,
              ),
              const SizedBox(height: 14),
              const _MascotFactCard(),
              const SizedBox(height: 14),
              _ProgressAndContinueCard(
                progress: progress,
                done: done,
                total: total,
                lesson: next,
                isResume: last != null,
                onContinue: () => onOpenLesson(next),
              ),
              const SizedBox(height: 16),
              _QuickMenuRow(
                onAchievements: onOpenAchievements,
                onShop: onOpenShop,
                onChat: onOpenChat,
                onDailyQuest: onOpenDailyQuest,
              ),
              const SizedBox(height: 16),
              const _SkyPhenomenonCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String name;
  final String levelLabel;
  final String? photoPath;
  final int stars;
  final VoidCallback onProfile;
  final VoidCallback onNotifications;

  const _TopBar({
    required this.name,
    required this.levelLabel,
    required this.photoPath,
    required this.stars,
    required this.onProfile,
    required this.onNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onProfile,
          borderRadius: BorderRadius.circular(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: OcinColors.surface,
                backgroundImage: photoPath != null
                    ? FileImage(File(photoPath!))
                    : null,
                child: photoPath == null
                    ? const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 26,
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: OcinColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      levelLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: OcinColors.lilac,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _PillIcon(
          icon: Icons.star_rounded,
          iconColor: OcinColors.amber,
          label: '$stars',
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onNotifications,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: OcinColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: OcinColors.line),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: OcinColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _PillIcon extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  const _PillIcon({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: OcinColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: OcinColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: OcinColors.ink,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

enum SpaceDivision { astrion, cosmera, astrovex }

extension on SpaceDivision {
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

class _MascotFactCard extends StatefulWidget {
  const _MascotFactCard();

  @override
  State<_MascotFactCard> createState() => _MascotFactCardState();
}

class _MascotFactCardState extends State<_MascotFactCard> {
  static const _rotationInterval = Duration(minutes: 2);
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_rotationInterval, (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % funFacts.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fact = funFacts[_index];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const HamsterMascot(size: 110, mood: MascotMood.wink),
        const SizedBox(width: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  decoration: BoxDecoration(
                    color: OcinColors.surface.withValues(alpha: 0.95),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                      bottomLeft: Radius.circular(4),
                    ),
                    border: Border.all(color: OcinColors.line),
                    boxShadow: [
                      BoxShadow(
                        color: OcinColors.indigo.withValues(alpha: 0.18),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hai! Ocin punya fakta seru ✨',
                        style: TextStyle(
                          color: OcinColors.mint,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: Text(
                          fact.body,
                          key: ValueKey(fact.body),
                          style: const TextStyle(
                            color: OcinColors.ink,
                            fontSize: 13,
                            height: 1.45,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sumber: ${fact.source.label}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: OcinColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressAndContinueCard extends StatelessWidget {
  final double progress;
  final int done;
  final int total;
  final Lesson lesson;
  final bool isResume;
  final VoidCallback onContinue;

  const _ProgressAndContinueCard({
    required this.progress,
    required this.done,
    required this.total,
    required this.lesson,
    required this.isResume,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OcinColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: OcinColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress belajarmu 📈',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: CustomPaint(
                  painter: _PieProgressPainter(progress: progress),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$percent%',
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: OcinColors.ink,
                          ),
                        ),
                        Text(
                          '$done/$total',
                          style: const TextStyle(
                            fontSize: 10,
                            color: OcinColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isResume ? 'Lanjutkan belajar' : 'Mulai belajar',
                      style: const TextStyle(
                        color: OcinColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: OcinColors.ink,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lesson.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: OcinColors.muted,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: FilledButton(
                        onPressed: onContinue,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          minimumSize: const Size(0, 38),
                        ),
                        child: Text(isResume ? 'Lanjutkan' : 'Mulai'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PieProgressPainter extends CustomPainter {
  final double progress;
  const _PieProgressPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final bg = Paint()
      ..color = OcinColors.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    final fg = Paint()
      ..shader = const LinearGradient(
        colors: [OcinColors.mint, OcinColors.indigo, OcinColors.lilac],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - 6, bg);
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 6),
      -math.pi / 2,
      sweep,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _PieProgressPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _QuickMenuRow extends StatelessWidget {
  final VoidCallback onAchievements;
  final VoidCallback onShop;
  final VoidCallback onChat;
  final VoidCallback onDailyQuest;

  const _QuickMenuRow({
    required this.onAchievements,
    required this.onShop,
    required this.onChat,
    required this.onDailyQuest,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickMenuItem(
            emoji: '🏆',
            label: 'Achievments',
            color: OcinColors.amber,
            onTap: onAchievements,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickMenuItem(
            emoji: '🛍️',
            label: 'Shop',
            color: OcinColors.peach,
            onTap: onShop,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickMenuItem(
            emoji: '💬',
            label: 'Chat',
            color: OcinColors.mint,
            onTap: onChat,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickMenuItem(
            emoji: '📅',
            label: 'Daily Quest',
            color: OcinColors.lilac,
            onTap: onDailyQuest,
          ),
        ),
      ],
    );
  }
}

class _QuickMenuItem extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickMenuItem({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: OcinColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: OcinColors.line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: OcinColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkyPhenomenonCard extends StatefulWidget {
  const _SkyPhenomenonCard();

  @override
  State<_SkyPhenomenonCard> createState() => _SkyPhenomenonCardState();
}

class _SkyPhenomenonCardState extends State<_SkyPhenomenonCard> {
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % skyEvents.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = skyEvents[_index];
    return Container(
      decoration: BoxDecoration(
        color: OcinColors.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: OcinColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 8,
                child: Image.asset(event.imageAsset, fit: BoxFit.cover),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        OcinColors.navy.withValues(alpha: 0.75),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                bottom: 12,
                right: 14,
                child: Text(
                  '${event.emoji}  ${event.title}',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.when,
                  style: const TextStyle(
                    color: OcinColors.lilac,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: Text(
                    event.body,
                    key: ValueKey(event.title),
                    style: const TextStyle(
                      color: OcinColors.ink,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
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

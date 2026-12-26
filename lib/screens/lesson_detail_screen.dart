import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../theme/ocin_theme.dart';
import '../widgets/common.dart';
import '../widgets/observatory.dart';

class LessonDetailScreen extends StatelessWidget {
  final Lesson lesson;
  final void Function(String question) onAskOcin;
  final Future<void> Function() onComplete;
  final VoidCallback onQuiz;
  final int? bestQuizScore;

  const LessonDetailScreen({
    super.key,
    required this.lesson,
    required this.onAskOcin,
    required this.onComplete,
    required this.onQuiz,
    this.bestQuizScore,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 248,
            pinned: true,
            backgroundColor: OcinColors.navy,
            surfaceTintColor: Colors.transparent,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Builder(
                builder: (context) {
                  final mood = switch (lesson.level) {
                    Level.pemula => SkyMood.dawn,
                    Level.menengah => SkyMood.nebula,
                    Level.lanjutan => SkyMood.deep,
                  };
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      ObservatoryBackdrop(
                        mood: mood,
                        child: const SizedBox.expand(),
                      ),
                      Positioned(
                        right: -40,
                        top: 20,
                        child: IgnorePointer(
                          child: Container(
                            width: 190,
                            height: 190,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  mood.accent.withValues(alpha: 0.25),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 90,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, OcinColors.navy],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 18,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFEDE2CC),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x66000000),
                                    blurRadius: 18,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Text(
                                lesson.emoji,
                                style: const TextStyle(fontSize: 32),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  HudLabel(
                                    '${lesson.category.toUpperCase()} · ${lesson.level.label.toUpperCase()} · ${lesson.minutes} MENIT',
                                    color: mood.accent,
                                    fontSize: 8.8,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    lesson.title,
                                    style: const TextStyle(
                                      fontFamily: 'Fredoka',
                                      color: Colors.white,
                                      fontSize: 25,
                                      fontWeight: FontWeight.w600,
                                      height: 1.12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.summary,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: OcinColors.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const OcinGuide(
                    message: 'Baca pelan-pelan. Ketuk "Tanya Ocin" di bawah kalau ada bagian yang masih bingung, ya!',
                    icon: Icons.chat_bubble_outline,
                  ),
                  const SizedBox(height: 22),
                  ...lesson.sections.map(
                    (section) => _SectionBlock(section: section),
                  ),
                  const SizedBox(height: 8),
                  _FactBox(facts: lesson.facts),
                  const SizedBox(height: 24),
                  SourceList(sources: lesson.sources),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('lesson-quiz'),
                      onPressed: onQuiz,
                      icon: const Icon(Icons.quiz_outlined),
                      label: Text(
                        bestQuizScore == null
                            ? 'Kerjakan kuis'
                            : 'Kerjakan kuis lagi · $bestQuizScore%',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onComplete,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Tandai materi selesai'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: OcinColors.mint,
                        side: BorderSide(
                          color: OcinColors.mint.withValues(alpha: 0.6),
                        ),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => onAskOcin('Jelaskan ${lesson.title}'),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Tanya Ocin tentang materi ini'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: OcinColors.lilac,
                        side: BorderSide(
                          color: OcinColors.lilac.withValues(alpha: 0.6),
                        ),
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  final LessonSection section;

  const _SectionBlock({required this.section});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 20,
                decoration: BoxDecoration(
                  color: OcinColors.indigo,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  section.heading,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(section.body, style: Theme.of(context).textTheme.bodyMedium),
          if (section.tip != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: OcinColors.mint.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline,
                    size: 17,
                    color: OcinColors.amber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      section.tip!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: OcinColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (section.sources.isNotEmpty) ...[
            const SizedBox(height: 10),
            SourceList(sources: section.sources, compact: true),
          ],
        ],
      ),
    );
  }
}

class _FactBox extends StatelessWidget {
  final List<String> facts;

  const _FactBox({required this.facts});

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 20,
      padding: const EdgeInsets.all(16),
      tint: OcinColors.amber,
      borderColor: OcinColors.amber.withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, size: 19, color: OcinColors.amber),
              const SizedBox(width: 8),
              Text(
                'Fakta cepat',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...facts.map(
            (fact) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 7),
                    child: CircleAvatar(
                      radius: 3,
                      backgroundColor: OcinColors.amber,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      fact,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: OcinColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

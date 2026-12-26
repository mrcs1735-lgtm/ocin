import 'package:material_ui/material_ui.dart';

import '../models/badge.dart';
import '../models/lesson.dart';
import '../models/quiz.dart';
import '../services/gamification_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/common.dart';
import '../widgets/mascot.dart';
import '../widgets/observatory.dart';

/// Kuis pilihan ganda untuk satu materi, lengkap dengan umpan balik,
/// penjelasan bersumber, hasil akhir, XP, dan tombol ulangi.
class QuizScreen extends StatefulWidget {
  final Lesson lesson;
  final Quiz quiz;
  final PreferencesService prefs;
  final VoidCallback onFinished;

  const QuizScreen({
    super.key,
    required this.lesson,
    required this.quiz,
    required this.prefs,
    required this.onFinished,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final GlobalKey _nextKey = GlobalKey();
  int _index = 0;
  int? _selected;
  int _correctCount = 0;
  int _xpEarned = 0;
  bool _finished = false;
  Set<String> _badgesBefore = const <String>{};
  int _levelBefore = 1;
  List<OcinBadge> _newBadges = const <OcinBadge>[];
  int? _levelAfter;

  QuizQuestion get _question => widget.quiz.questions[_index];

  bool get _isLast => _index + 1 >= widget.quiz.questions.length;

  @override
  void initState() {
    super.initState();
    _badgesBefore = GamificationService.unlockedIds(widget.prefs);
    _levelBefore = GamificationService.levelForXp(widget.prefs.quizXp);
  }

  void _answer(int optionIndex) {
    if (_selected != null) return;
    setState(() {
      _selected = optionIndex;
      if (optionIndex == _question.correctIndex) _correctCount++;
    });
    // Umpan balik dan tombol lanjut muncul di bawah layar; bawa ke viewport.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _nextKey.currentContext;
      if (context != null && mounted) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _next() async {
    if (_selected == null) return;

    if (_isLast) {
      final xp = await widget.prefs.recordQuizResult(
        lessonId: widget.lesson.id,
        correct: _correctCount,
        total: widget.quiz.questions.length,
      );
      if (!mounted) return;
      final levelNow = GamificationService.levelForXp(widget.prefs.quizXp);
      setState(() {
        _xpEarned = xp;
        _finished = true;
        _newBadges = GamificationService.newlyUnlocked(
          widget.prefs,
          _badgesBefore,
        );
        if (levelNow > _levelBefore) _levelAfter = levelNow;
      });
      widget.onFinished();
      return;
    }

    setState(() {
      _index++;
      _selected = null;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _selected = null;
      _correctCount = 0;
      _xpEarned = 0;
      _finished = false;
      _newBadges = const <OcinBadge>[];
      _levelAfter = null;
      _badgesBefore = GamificationService.unlockedIds(widget.prefs);
      _levelBefore = GamificationService.levelForXp(widget.prefs.quizXp);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Kuis: ${widget.lesson.title}')),
      body: ObservatoryBackdrop(
        mood: SkyMood.deep,
        child: SafeArea(
          child: _finished ? _buildResult(context) : _buildQuestion(context),
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final total = widget.quiz.questions.length;
    final question = _question;
    final answered = _selected != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Soal ${_index + 1} dari $total',
                style: const TextStyle(
                  color: OcinColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '✅ $_correctCount benar',
                style: const TextStyle(
                  color: OcinColors.mint,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (_index + 1) / total,
              minHeight: 7,
              backgroundColor: OcinColors.line,
              valueColor: const AlwaysStoppedAnimation<Color>(
                OcinColors.indigo,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: OcinColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: OcinColors.line),
            ),
            child: Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontSize: 17, height: 1.35),
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(question.options.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionTile(
                index: i,
                label: question.options[i],
                state: _optionState(question, i, answered),
                onTap: () => _answer(i),
              ),
            );
          }),
          if (answered) ...[
            const SizedBox(height: 4),
            _Feedback(
              question: question,
              isCorrect: _selected == question.correctIndex,
            ),
            const SizedBox(height: 14),
            KeyedSubtree(
              key: const Key('quiz-next'),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: _nextKey,
                  onPressed: _next,
                  icon: Icon(
                    _isLast ? Icons.emoji_events_outlined : Icons.arrow_forward,
                  ),
                  label: Text(_isLast ? 'Lihat hasil' : 'Soal berikutnya'),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  _OptionState _optionState(QuizQuestion question, int index, bool answered) {
    if (!answered) return _OptionState.neutral;
    if (index == question.correctIndex) return _OptionState.correct;
    if (index == _selected) return _OptionState.wrong;
    return _OptionState.neutral;
  }

  Widget _buildResult(BuildContext context) {
    final total = widget.quiz.questions.length;
    final score = (_correctCount * 100 / total).round();
    final best = widget.prefs.quizBestScore(widget.lesson.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          const HamsterMascot(size: 100, mood: MascotMood.wink),
          const SizedBox(height: 8),
          const Text(
            'Kuis selesai!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: OcinColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.lesson.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: OcinColors.muted),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: OcinColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: OcinColors.line),
            ),
            child: Column(
              children: [
                Text(
                  '$score%',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 44,
                    fontWeight: FontWeight.w700,
                    color: OcinColors.mint,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$_correctCount dari $total jawaban benar',
                  style: const TextStyle(fontSize: 13, color: OcinColors.ink),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _ResultStat(
                        icon: Icons.stars_rounded,
                        label: 'XP kuis',
                        value: '+$_xpEarned',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ResultStat(
                        icon: Icons.whatshot,
                        label: 'Streak',
                        value: '${widget.prefs.quizStreak} hari',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Skor terbaik kamu: $best%',
                  style: const TextStyle(fontSize: 12, color: OcinColors.muted),
                ),
              ],
            ),
          ),
          if (_levelAfter != null) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('quiz-level-up'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: OcinColors.indigo.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: OcinColors.indigo.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                '⬆️ Naik level! Level $_levelAfter · '
                '${GamificationService.tierForXp(widget.prefs.quizXp).title}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: OcinColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
          if (_newBadges.isNotEmpty) ...[
            const SizedBox(height: 12),
            _NewBadgeBanner(badges: _newBadges),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            key: const Key('quiz-restart'),
            onPressed: _restart,
            icon: const Icon(Icons.replay_outlined),
            label: const Text('Ulangi kuis'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('quiz-back'),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Kembali ke materi'),
          ),
          const SizedBox(height: 24),
          SourceList(sources: widget.lesson.sources),
        ],
      ),
    );
  }
}

enum _OptionState { neutral, correct, wrong }

class _OptionTile extends StatelessWidget {
  final int index;
  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  const _OptionTile({
    required this.index,
    required this.label,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptionState.correct => OcinColors.mint,
      _OptionState.wrong => OcinColors.peach,
      _OptionState.neutral => OcinColors.line,
    };
    final background = switch (state) {
      _OptionState.correct => OcinColors.mint.withValues(alpha: 0.16),
      _OptionState.wrong => OcinColors.peach.withValues(alpha: 0.16),
      _OptionState.neutral => OcinColors.surface,
    };
    final icon = switch (state) {
      _OptionState.correct => Icons.check_circle,
      _OptionState.wrong => Icons.cancel,
      _OptionState.neutral => null,
    };

    return InkWell(
      key: Key('quiz-option-$index'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color,
            width: state == _OptionState.neutral ? 1 : 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                String.fromCharCode(65 + index),
                style: const TextStyle(
                  color: OcinColors.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: OcinColors.ink,
                  fontSize: 13.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (icon != null) Icon(icon, color: color, size: 19),
          ],
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  final QuizQuestion question;
  final bool isCorrect;

  const _Feedback({required this.question, required this.isCorrect});

  @override
  Widget build(BuildContext context) {
    final color = isCorrect ? OcinColors.mint : OcinColors.amber;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.lightbulb,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                isCorrect ? 'Benar! 🎉' : 'Belum tepat — cari tahu yuk',
                style: const TextStyle(
                  color: OcinColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            question.explanation,
            style: const TextStyle(
              color: OcinColors.muted,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          SourceList(sources: [question.source]),
        ],
      ),
    );
  }
}

class _NewBadgeBanner extends StatelessWidget {
  final List<OcinBadge> badges;

  const _NewBadgeBanner({required this.badges});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('quiz-new-badges'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OcinColors.amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OcinColors.amber.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🏅 Badge baru!',
            style: TextStyle(
              color: OcinColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: badges
                .map(
                  (badge) => Chip(
                    avatar: Icon(badge.icon, size: 15, color: badge.color),
                    label: Text(
                      badge.title,
                      style: const TextStyle(
                        fontSize: 11,
                        color: OcinColors.ink,
                      ),
                    ),
                    backgroundColor: badge.color.withValues(alpha: 0.18),
                    side: BorderSide.none,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ResultStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OcinColors.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: OcinColors.lilac, size: 18),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              color: OcinColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: OcinColors.muted),
          ),
        ],
      ),
    );
  }
}

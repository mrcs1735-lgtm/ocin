import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/lesson.dart';
import '../theme/ocin_theme.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (action != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class PremiumBadge extends StatelessWidget {
  final bool compact;

  const PremiumBadge({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: OcinColors.amber,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 13, color: OcinColors.navy),
          if (!compact) ...[
            const SizedBox(width: 4),
            const Text(
              'PREMIUM',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: OcinColors.navy,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class LevelPill extends StatelessWidget {
  final String label;
  final Color color;

  const LevelPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: OcinColors.ink,
        ),
      ),
    );
  }
}

class SourceList extends StatelessWidget {
  final List<LessonSource> sources;

  /// Dipakai untuk sumber tambahan per bagian materi agar tidak mengulang
  /// judul "Sumber ilmiah" di setiap paragraf.
  final bool compact;

  const SourceList({super.key, required this.sources, this.compact = false});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        children: sources
            .map(
              (source) => ActionChip(
                key: Key('compact-source-${source.url}'),
                avatar: const Icon(
                  Icons.link,
                  size: 14,
                  color: OcinColors.indigo,
                ),
                label: Text(
                  source.label,
                  style: const TextStyle(fontSize: 11, color: OcinColors.ink),
                ),
                backgroundColor: OcinColors.cream,
                side: BorderSide.none,
                onPressed: () => _launch(source.url),
              ),
            )
            .toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.verified_outlined,
              size: 18,
              color: OcinColors.mint,
            ),
            const SizedBox(width: 8),
            Text(
              'Sumber ilmiah',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...sources.map(
          (source) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => _launch(source.url),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: OcinColors.cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link, size: 16, color: OcinColors.indigo),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        source.label,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: OcinColors.ink,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.open_in_new,
                      size: 15,
                      color: OcinColors.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class StarField extends StatelessWidget {
  const StarField({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _StarPainter()));
  }
}

class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 42; i++) {
      final x = ((i * 37 + 11) % 100) / 100 * size.width;
      final y = ((i * 61 + 7) % 100) / 100 * size.height;
      final radius = i % 5 == 0 ? 1.9 : 1.0;
      final alpha = i % 3 == 0 ? 0.85 : 0.4;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

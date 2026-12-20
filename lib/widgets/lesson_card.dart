import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../theme/ocin_theme.dart';
import 'common.dart';

class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onTap;

  const LessonCard({super.key, required this.lesson, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: OcinColors.surface,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: OcinColors.navy.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [lesson.colorA, lesson.colorB],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    lesson.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const Spacer(),
                if (lesson.premium) const PremiumBadge(compact: true),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              lesson.title,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: OcinColors.ink,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              lesson.category,
              style: const TextStyle(fontSize: 11, color: OcinColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

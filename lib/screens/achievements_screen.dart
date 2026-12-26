import 'package:material_ui/material_ui.dart';

import '../models/badge.dart';
import '../services/gamification_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/observatory.dart';

class AchievementsScreen extends StatelessWidget {
  final PreferencesService prefs;

  const AchievementsScreen({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final unlocked = GamificationService.unlockedIds(prefs);
    final xp = prefs.quizXp;
    final level = GamificationService.levelForXp(xp);
    final tier = GamificationService.tierForXp(xp);
    final next = GamificationService.nextTier(xp);
    final toNext = GamificationService.xpToNext(xp);
    final progress = GamificationService.progressToNext(xp);

    return Scaffold(
      backgroundColor: OcinColors.navy,
      appBar: AppBar(title: const Text('Achievements')),
      body: ObservatoryBackdrop(
        mood: SkyMood.nebula,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          children: [
            GlassPanel(
              blur: true,
              radius: 26,
              tint: tier.color,
              borderColor: tier.color.withValues(alpha: 0.36),
              hudCorners: true,
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  GlowRing(
                    progress: progress,
                    size: 78,
                    strokeWidth: 6,
                    color: tier.color,
                    child: Icon(tier.icon, color: tier.color, size: 27),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HudLabel(
                          'JURNAL PILOT · LEVEL $level',
                          color: tier.color,
                          fontSize: 8.8,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          tier.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${unlocked.length}/${GamificationService.badges.length} badge terbuka · $xp XP',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: OcinColors.muted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          next == null
                              ? 'Level maksimum tercapai'
                              : '$toNext XP lagi menuju level ${level + 1}',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: tier.color.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const OcinGuide(
              message: 'Setiap misi yang selesai jadi stiker di jurnal ini. Kumpulkan semuanya, ya!',
              icon: Icons.emoji_events_rounded,
              accent: Color(0xFFC7A6F5),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: HudLabel('KOLEKSI STIKER MISI', fontSize: 9.5),
                ),
                const SizedBox(width: 8),
                HudLabel(
                  '${unlocked.length}/${GamificationService.badges.length}',
                  color: const Color(0xFFC7A6F5),
                  fontSize: 9.5,
                ),
              ],
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.45,
              ),
              itemCount: GamificationService.badges.length,
              itemBuilder: (context, index) {
                final badge = GamificationService.badges[index];
                return _BadgeTile(
                  badge: badge,
                  unlocked: unlocked.contains(badge.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final OcinBadge badge;
  final bool unlocked;
  const _BadgeTile({required this.badge, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    final iconColor = unlocked
        ? badge.color
        : OcinColors.paperMuted.withValues(alpha: 0.55);
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: unlocked
            ? Color.alphaBlend(
                badge.color.withValues(alpha: 0.14),
                const Color(0xFF262119),
              )
            : const Color(0xCC1B1F27),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: unlocked
              ? badge.color.withValues(alpha: 0.62)
              : OcinColors.paperLine.withValues(alpha: 0.7),
        ),
        boxShadow: unlocked
            ? [
                BoxShadow(
                  color: badge.color.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.14),
              border: Border.all(color: iconColor.withValues(alpha: 0.42)),
            ),
            child: Icon(badge.icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  badge.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: unlocked
                        ? OcinColors.paperInk
                        : OcinColors.paperMuted.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked ? badge.description : 'Terkunci',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    height: 1.15,
                    color: unlocked
                        ? OcinColors.paperMuted
                        : OcinColors.paperMuted.withValues(alpha: 0.45),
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

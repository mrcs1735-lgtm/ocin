import 'package:material_ui/material_ui.dart';

import '../models/badge.dart';
import '../services/gamification_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';

class AchievementsScreen extends StatelessWidget {
  final PreferencesService prefs;

  const AchievementsScreen({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final unlocked = GamificationService.unlockedIds(prefs);
    final xp = prefs.quizXp;
    final level = GamificationService.levelForXp(xp);
    final tier = GamificationService.tierForXp(xp);

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [OcinColors.navySoft, OcinColors.indigo],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(tier.icon, color: OcinColors.amber),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LEVEL $level · ${tier.title}',
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${unlocked.length}/${GamificationService.badges.length} badge terbuka · $xp XP',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.6,
            ),
            itemCount: GamificationService.badges.length,
            itemBuilder: (context, index) {
              final badge = GamificationService.badges[index];
              final isUnlocked = unlocked.contains(badge.id);
              return _BadgeTile(badge: badge, unlocked: isUnlocked);
            },
          ),
        ],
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
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: unlocked
            ? badge.color.withValues(alpha: 0.14)
            : OcinColors.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked
              ? badge.color.withValues(alpha: 0.6)
              : OcinColors.line,
        ),
      ),
      child: Row(
        children: [
          Icon(
            badge.icon,
            color: unlocked ? badge.color : OcinColors.muted,
            size: 21,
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
                    color: unlocked ? OcinColors.ink : OcinColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked ? badge.description : 'Terkunci',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: OcinColors.muted,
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

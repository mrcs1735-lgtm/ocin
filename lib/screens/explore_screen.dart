import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/sky_events.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/ocin_sidebar.dart';
import 'physics_math_screen.dart';

class ExploreScreen extends StatelessWidget {
  final PreferencesService prefs;
  final VoidCallback onOpenMenu;
  final VoidCallback onPremium;

  const ExploreScreen({
    super.key,
    required this.prefs,
    required this.onOpenMenu,
    required this.onPremium,
  });

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                SidebarMenuButton(
                  key: const Key('open-sidebar-explore'),
                  onTap: onOpenMenu,
                ),
                const SizedBox(width: 6),
                Text(
                  'Eksplore 🚀',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Jelajahi fenomena langit dan rumus astronomi.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            _ExploreCard(
              emoji: '🧮',
              title: 'Physics & Math',
              subtitle: 'Rumus gravitasi, Kepler, paralaks, dan lainnya.',
              color: OcinColors.indigo,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PhysicsMathScreen(prefs: prefs, onPremium: onPremium),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                const Text('🔭', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  'Fenomena langit',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...skyEvents.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: OcinColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: OcinColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        child: AspectRatio(
                          aspectRatio: 16 / 7,
                          child: Image.asset(
                            event.imageAsset,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${event.emoji} ${event.title}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              event.when,
                              style: const TextStyle(
                                fontSize: 11,
                                color: OcinColors.lilac,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              event.body,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.5,
                                color: OcinColors.ink,
                              ),
                            ),
                            const SizedBox(height: 10),
                            InkWell(
                              onTap: () => _launch(event.source.url),
                              child: Text(
                                'Sumber: ${event.source.label}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: OcinColors.lilac,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _ExploreCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ExploreCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: OcinColors.muted),
          ],
        ),
      ),
    );
  }
}

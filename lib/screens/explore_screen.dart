import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/sky_events.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/observatory.dart';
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
    const accents = [
      OcinColors.amber,
      OcinColors.mint,
      Color(0xFF8ED9C5),
      OcinColors.peach,
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            ObservatoryHeader(
              leading: SidebarMenuButton(
                key: const Key('open-sidebar-explore'),
                onTap: onOpenMenu,
              ),
              kicker: 'JENDELA 02 · MALAM BINTANG',
              title: 'Eksplore',
              subtitle: 'Jelajahi fenomena langit dan rumus astronomi.',
              mood: SkyMood.night,
            ),
            const SizedBox(height: 14),
            const OcinGuide(
              message: 'Foto-foto di jurnal ini asli dari NASA. Ketuk sumbernya untuk melihat lebih jauh!',
              icon: Icons.travel_explore_rounded,
              accent: OcinColors.mint,
            ),
            const SizedBox(height: 22),
            GlassPanel(
              blur: true,
              radius: 24,
              tint: OcinColors.mint,
              borderColor: OcinColors.mint.withValues(alpha: 0.36),
              hudCorners: true,
              padding: const EdgeInsets.all(16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PhysicsMathScreen(prefs: prefs, onPremium: onPremium),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: OcinColors.mint.withValues(alpha: 0.16),
                      border: Border.all(
                        color: OcinColors.mint.withValues(alpha: 0.55),
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: OcinColors.mint.withValues(alpha: 0.25),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.calculate_rounded,
                      color: OcinColors.mint,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const HudLabel(
                          'RUANG HITUNG · HUD',
                          color: OcinColors.mint,
                          fontSize: 8.8,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Physics & Math',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rumus gravitasi, Kepler, paralaks, dan lainnya.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: OcinColors.mint,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: OcinColors.mint.withValues(alpha: 0.14),
                    border: Border.all(
                      color: OcinColors.mint.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.nights_stay_rounded,
                    color: OcinColors.mint,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Fenomena langit',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const HudLabel('4 CATATAN', fontSize: 8.5),
              ],
            ),
            const SizedBox(height: 16),
            ...List.generate(skyEvents.length, (i) {
              final event = skyEvents[i];
              final accent = accents[i % accents.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    JournalCard(
                      padding: const EdgeInsets.fromLTRB(14, 22, 14, 16),
                      radius: 22,
                      showTape: true,
                      tapeLeft: i.isEven,
                      tapeTilt: i.isEven ? -0.07 : 0.07,
                      tapeWidth: 68,
                      tapeColor: accent,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PolaroidPhoto(
                            asset: event.imageAsset,
                            label: event.title,
                            angle: i.isEven ? -0.018 : 0.018,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.28),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.event_rounded,
                                        size: 12,
                                        color: accent,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          event.when,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            height: 1.25,
                                            fontWeight: FontWeight.w700,
                                            color: accent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              HudLabel(
                                'CATATAN #0${i + 1}',
                                color: OcinColors.paperMuted,
                                fontSize: 8.5,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            event.body,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.55,
                              color: OcinColors.paperInk.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 1,
                            color: OcinColors.paperLine.withValues(alpha: 0.7),
                          ),
                          const SizedBox(height: 10),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _launch(event.source.url),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.link_rounded,
                                  size: 15,
                                  color: accent,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Sumber: ${event.source.label}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: accent,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.open_in_new_rounded,
                                  size: 14,
                                  color: accent.withValues(alpha: 0.8),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -12,
                      right: 16,
                      child: Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFEDE2CC),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x55000000),
                              blurRadius: 10,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Text(
                          event.emoji,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

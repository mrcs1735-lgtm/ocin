import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/formulas.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/common.dart';
import '../widgets/observatory.dart';

class PhysicsMathScreen extends StatelessWidget {
  final PreferencesService prefs;
  final VoidCallback onPremium;

  const PhysicsMathScreen({
    super.key,
    required this.prefs,
    required this.onPremium,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OcinColors.navy,
      body: ObservatoryBackdrop(
        mood: SkyMood.nebula,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 190,
              pinned: true,
              backgroundColor: OcinColors.navy,
              surfaceTintColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ObservatoryBackdrop(
                      mood: SkyMood.nebula,
                      child: SizedBox.expand(),
                    ),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 64,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, OcinColors.navy],
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 20,
                      bottom: 20,
                      child: SkyPortal(
                        mood: SkyMood.nebula,
                        width: 72,
                        height: 88,
                      ),
                    ),
                    const Positioned(
                      left: 20,
                      right: 106,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HudLabel(
                            'JENDELA HITUNG · HUD',
                            color: Color(0xFFC7A6F5),
                            fontSize: 8.8,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Physics & Math',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Rumus di balik fenomena alam semesta',
                            style: TextStyle(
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
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                child: GlassPanel(
                  radius: 18,
                  padding: const EdgeInsets.all(14),
                  tint: const Color(0xFFC7A6F5),
                  borderColor: const Color(0xFFC7A6F5).withValues(alpha: 0.28),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFC7A6F5)
                              .withValues(alpha: 0.16),
                          border: Border.all(
                            color: const Color(0xFFC7A6F5)
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Icon(
                          Icons.calculate_rounded,
                          color: Color(0xFFC7A6F5),
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Ketuk rumus untuk melihat arti variabel, langkah '
                          'penyelesaian, dan contohnya.',
                          style: TextStyle(fontSize: 12.5, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverList.builder(
              itemCount: formulas.length,
              itemBuilder: (context, index) {
                final formula = formulas[index];
                final locked = formula.premium && !prefs.isPremium;
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    index == 0 ? 10 : 6,
                    20,
                    index == formulas.length - 1 ? 28 : 6,
                  ),
                  child: _FormulaCard(
                    formula: formula,
                    locked: locked,
                    onPremium: onPremium,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FormulaCard extends StatelessWidget {
  final PhysicsFormula formula;
  final bool locked;
  final VoidCallback onPremium;

  const _FormulaCard({
    required this.formula,
    required this.locked,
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
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        backgroundColor: OcinColors.surface,
        collapsedBackgroundColor: OcinColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        leading: CircleAvatar(
          child: Text(formula.icon, style: const TextStyle(fontSize: 20)),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                formula.title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: OcinColors.ink,
                ),
              ),
            ),
            if (formula.premium) const PremiumBadge(compact: true),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            formula.formula,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: OcinColors.indigo,
            ),
          ),
        ),
        onExpansionChanged: (expanded) {
          if (expanded && locked) onPremium();
        },
        children: locked
            ? [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 32,
                        color: OcinColors.ink,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Rumus ini termasuk materi premium.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: onPremium,
                        child: const Text('Lihat paket Premium'),
                      ),
                    ],
                  ),
                ),
              ]
            : [
                Text(
                  formula.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: OcinColors.navy,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    formula.formula,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Arti variabel',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: OcinColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                ...formula.variables.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 62,
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: OcinColors.indigo,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: OcinColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Langkah penyelesaian',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: OcinColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                ...formula.steps.map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          size: 16,
                          color: OcinColors.mint,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.45,
                                color: OcinColors.ink,
                              ),
                              children: [
                                TextSpan(
                                  text: '${step.title}. ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(text: step.detail),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: OcinColors.amber.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Contoh: ${formula.example}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: OcinColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => _launch(formula.source.url),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_outlined,
                        size: 16,
                        color: OcinColors.mint,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          formula.source.label,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: OcinColors.indigo,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: OcinColors.muted,
                      ),
                    ],
                  ),
                ),
              ],
      ),
    );
  }
}

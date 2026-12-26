import 'package:material_ui/material_ui.dart';

import '../theme/ocin_theme.dart';
import '../widgets/observatory.dart';

/// Ruang observatorium untuk fitur yang sedang disiapkan.
class SimpleInfoScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;
  final String? subtitle;
  final SkyMood mood;
  final String kicker;
  final String? ocinMessage;

  /// Bila diisi, latar memakai foto aset ini (full-screen) menggantikan
  /// latar observatorium prosedural.
  final String? backgroundAsset;

  /// Tampilkan jendela langit kecil di atas kartu.
  final bool showPortal;

  const SimpleInfoScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
    this.subtitle,
    this.mood = SkyMood.night,
    this.kicker = 'RUANG OBSERVATORI',
    this.ocinMessage,
    this.backgroundAsset,
    this.showPortal = true,
  });

  @override
  Widget build(BuildContext context) {
    final accent = mood.accent;
    final photo = backgroundAsset;
    final content = SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          photo == null
              ? 18
              : MediaQuery.paddingOf(context).top + kToolbarHeight + 8,
          24,
          36,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                if (showPortal) ...[
                  SkyPortal(mood: mood, width: 146, height: 164),
                  const SizedBox(height: 22),
                ],
                GlassPanel(
                  blur: true,
                  radius: 26,
                  tint: accent,
                  borderColor: accent.withValues(alpha: 0.34),
                  hudCorners: true,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: 0.14),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(icon, color: accent, size: 22),
                      ),
                      const SizedBox(height: 12),
                      HudLabel(kicker, color: accent, fontSize: 9),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontSize: 26),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: accent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        message,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontSize: 13, height: 1.55),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                OcinGuide(
                  message: ocinMessage ?? 'Ruang ini sedang aku siapkan. Nanti kita jelajahi bersama, ya!',
                  icon: icon,
                  accent: accent,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (photo == null) {
      return Scaffold(
        backgroundColor: OcinColors.navy,
        appBar: AppBar(title: Text(title)),
        body: ObservatoryBackdrop(mood: mood, child: content),
      );
    }

    return Scaffold(
      backgroundColor: OcinColors.navy,
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: Text(title)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(photo, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x73131923),
                  Color(0x99131923),
                  Color(0xC2131923),
                ],
                stops: [0.0, 0.44, 1.0],
              ),
            ),
          ),
          content,
        ],
      ),
    );
  }
}

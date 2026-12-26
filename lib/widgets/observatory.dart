import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/ocin_theme.dart';

/// Suasana langit untuk tiap "jendela" ruang Ocin.
enum SkyMood { dawn, night, warm, nebula, deep }

extension SkyMoodStyle on SkyMood {
  Color get accent => switch (this) {
    SkyMood.dawn => OcinColors.amber,
    SkyMood.night => OcinColors.mint,
    SkyMood.warm => OcinColors.peach,
    SkyMood.nebula => const Color(0xFFC7A6F5),
    SkyMood.deep => const Color(0xFF8ED9C5),
  };

  Color get glow => switch (this) {
    SkyMood.dawn => const Color(0xFFF2C879),
    SkyMood.night => const Color(0xFF6C8FD6),
    SkyMood.warm => const Color(0xFFE58B6B),
    SkyMood.nebula => const Color(0xFF9B6BD6),
    SkyMood.deep => const Color(0xFF4FA69B),
  };

  /// Langit di dalam jendela observatorium (jauh lebih terang dari latar).
  List<Color> get skyColors => switch (this) {
    SkyMood.dawn => const [
      Color(0xFF101A2E),
      Color(0xFF33335A),
      Color(0xFFC96F55),
      Color(0xFFF2C879),
    ],
    SkyMood.night => const [
      Color(0xFF070B18),
      Color(0xFF101E3C),
      Color(0xFF23406B),
      Color(0xFF4E6E9E),
    ],
    SkyMood.warm => const [
      Color(0xFF191216),
      Color(0xFF3A221E),
      Color(0xFF8E4636),
      Color(0xFFD97757),
    ],
    SkyMood.nebula => const [
      Color(0xFF0F0D20),
      Color(0xFF2A1E4A),
      Color(0xFF5B3E7E),
      Color(0xFF9B6B9E),
    ],
    SkyMood.deep => const [
      Color(0xFF050A12),
      Color(0xFF0D2430),
      Color(0xFF1C4A52),
      Color(0xFF3F8A84),
    ],
  };
}

/// Label kecil bergaya HUD kokpit (huruf kapital, renggang).
class HudLabel extends StatelessWidget {
  final String text;
  final Color? color;
  final double fontSize;

  const HudLabel(this.text, {super.key, this.color, this.fontSize = 10});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: fontSize,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w600,
        color: color ?? OcinColors.muted,
      ),
    );
  }
}

/// Latar observatorium gelap dengan bintang dan pendar suasana.
class ObservatoryBackdrop extends StatelessWidget {
  final SkyMood mood;
  final Widget child;

  const ObservatoryBackdrop({
    super.key,
    required this.mood,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF080D15),
                OcinColors.navy,
                Color.alphaBlend(
                  mood.accent.withValues(alpha: 0.12),
                  OcinColors.navySoft,
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _StarsPainter(
              seed: 40 + mood.index * 7,
              count: 78,
              tint: mood.accent,
            ),
          ),
        ),
        Positioned(
          top: -110,
          right: -70,
          child: _GlowOrb(
            size: 250,
            color: mood.accent.withValues(alpha: 0.18),
          ),
        ),
        Positioned(
          bottom: -130,
          left: -80,
          child: _GlowOrb(size: 290, color: mood.glow.withValues(alpha: 0.12)),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      ),
    );
  }
}

/// Jendela langit berbentuk lengkung kapal / observatorium.
class SkyPortal extends StatelessWidget {
  final SkyMood mood;
  final double width;
  final double height;

  const SkyPortal({
    super.key,
    this.mood = SkyMood.night,
    this.width = 72,
    this.height = 92,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: Radius.circular(width),
      bottom: const Radius.circular(22),
    );
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: mood.glow.withValues(alpha: 0.28),
            blurRadius: 22,
            spreadRadius: 1,
          ),
          const BoxShadow(
            color: Color(0x55000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: mood.skyColors,
                ),
              ),
            ),
            CustomPaint(
              painter: _StarsPainter(
                seed: 17 + mood.index * 13,
                count: 22,
                tint: mood.accent,
              ),
            ),
            // Planet kecil yang menggantung di jendela.
            Positioned(
              right: width * 0.18,
              top: height * 0.22,
              child: Container(
                width: width * 0.24,
                height: width * 0.24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      mood.accent.withValues(alpha: 0.95),
                      mood.glow.withValues(alpha: 0.5),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: mood.accent.withValues(alpha: 0.7),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
            // Garis orbit tipis.
            Positioned(
              left: width * 0.08,
              right: width * 0.04,
              bottom: height * 0.26,
              child: Transform.rotate(
                angle: -0.35,
                child: Container(
                  height: 1.2,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
            // Siluet horizon bawah.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: height * 0.24,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC070A12)],
                  ),
                ),
              ),
            ),
            // Bingkai kaca dalam.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 1.2,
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

/// Panel kaca bergaya HUD dengan tepi bercahaya dan sudut bidik.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? tint;
  final Color? borderColor;
  final bool hudCorners;
  final bool blur;
  final VoidCallback? onTap;

  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.tint,
    this.borderColor,
    this.hudCorners = false,
    this.blur = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = tint;
    final topColor = accent == null
        ? const Color(0xE61E2938)
        : Color.alphaBlend(
            accent.withValues(alpha: 0.24),
            const Color(0xFF1B2433),
          ).withValues(alpha: 0.9);
    final bottomColor = accent == null
        ? const Color(0xCC101823)
        : Color.alphaBlend(
            accent.withValues(alpha: 0.08),
            const Color(0xFF101823),
          ).withValues(alpha: 0.84);
    final border =
        borderColor ??
        (accent == null
            ? Colors.white.withValues(alpha: 0.12)
            : accent.withValues(alpha: 0.36));
    final cornersColor = accent == null
        ? Colors.white.withValues(alpha: 0.18)
        : accent.withValues(alpha: 0.6);

    Widget content = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topColor, bottomColor],
        ),
        border: Border.all(color: border, width: 1),
      ),
      padding: padding,
      child: hudCorners
          ? Stack(
              children: [
                child,
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: HudCornersPainter(
                        color: cornersColor,
                        inset: 7,
                        length: 11,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : child,
    );

    if (blur) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: content,
        ),
      );
    }

    Widget panel = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
          if (accent != null)
            BoxShadow(
              color: accent.withValues(alpha: 0.1),
              blurRadius: 26,
              spreadRadius: 1,
            ),
        ],
      ),
      child: content,
    );

    if (onTap != null) {
      panel = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: panel,
      );
    }
    return panel;
  }
}

/// Sudut bidik HUD di empat sudut panel.
class HudCornersPainter extends CustomPainter {
  final Color color;
  final double inset;
  final double length;
  final double strokeWidth;

  const HudCornersPainter({
    required this.color,
    this.inset = 8,
    this.length = 12,
    this.strokeWidth = 1.3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final l = inset;
    final r = size.width - inset;
    final t = inset;
    final b = size.height - inset;

    final path = Path()
      ..moveTo(l, t + length)
      ..lineTo(l, t)
      ..lineTo(l + length, t)
      ..moveTo(r - length, t)
      ..lineTo(r, t)
      ..lineTo(r, t + length)
      ..moveTo(r, b - length)
      ..lineTo(r, b)
      ..lineTo(r - length, b)
      ..moveTo(l + length, b)
      ..lineTo(l, b)
      ..lineTo(l, b - length);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant HudCornersPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.inset != inset ||
      oldDelegate.length != length;
}

/// Cincin progres bercahaya untuk level dan progres deck.
class GlowRing extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color color;
  final Widget? child;

  const GlowRing({
    super.key,
    required this.progress,
    this.size = 60,
    this.strokeWidth = 5,
    this.color = OcinColors.amber,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GlowRingPainter(
          progress: progress.clamp(0.0, 1.0),
          color: color,
          trackColor: Colors.white.withValues(alpha: 0.1),
          strokeWidth: strokeWidth,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _GlowRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  const _GlowRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = trackColor,
    );
    if (progress <= 0) return;

    final sweep = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 1.9
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.38)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, strokeWidth * 0.85),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _GlowRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Pita washi untuk kartu jurnal.
class WashiTape extends StatelessWidget {
  final double width;
  final double height;
  final Color color;

  const WashiTape({
    super.key,
    this.width = 58,
    this.height = 17,
    this.color = OcinColors.amber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.55),
        border: Border.symmetric(
          horizontal: BorderSide(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Container(height: 1, color: color.withValues(alpha: 0.5)),
    );
  }
}

/// Cap/stempel status ala jurnal (mis. SELESAI, AKTIF, BARU).
class StampLabel extends StatelessWidget {
  final String label;
  final Color color;
  final double fontSize;

  const StampLabel({
    super.key,
    required this.label,
    required this.color,
    this.fontSize = 9,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.06,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.8), width: 1.3),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Kartu kertas jurnal hangat gelap dengan pita washi opsional.
class JournalCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool showTape;
  final bool tapeLeft;
  final double tapeTilt;
  final double tapeWidth;
  final Color? tapeColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  const JournalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.showTape = true,
    this.tapeLeft = true,
    this.tapeTilt = -0.06,
    this.tapeWidth = 58,
    this.tapeColor,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2C261F), Color(0xFF201B16)],
        ),
        border: Border.all(
          color: borderColor ?? OcinColors.paperLine,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );

    Widget result = Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        if (showTape)
          Positioned(
            top: -8,
            left: tapeLeft ? 18 : null,
            right: tapeLeft ? null : 18,
            child: Transform.rotate(
              angle: tapeTilt,
              child: WashiTape(
                width: tapeWidth,
                color: tapeColor ?? OcinColors.amber,
              ),
            ),
          ),
      ],
    );

    if (onTap != null) {
      result = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: result,
      );
    }
    return result;
  }
}

/// Polaroid foto NASA dengan bingkai krem dan caption ala jurnal.
class PolaroidPhoto extends StatelessWidget {
  final String asset;
  final String label;
  final String tag;
  final double angle;

  const PolaroidPhoto({
    super.key,
    required this.asset,
    required this.label,
    this.tag = 'NASA · FOTO ASLI',
    this.angle = -0.018,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEDE2CC),
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 14,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.asset(asset, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 9),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2A221A),
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  tag,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Color(0xFF8A7658),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Ocin kecil yang menemani tiap ruang dengan pesan kontekstual.
class OcinGuide extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color? accent;

  const OcinGuide({
    super.key,
    required this.message,
    required this.icon,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ?? OcinColors.amber;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 64,
          height: 70,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 56,
                height: 56,
                margin: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.22),
                      color.withValues(alpha: 0.03),
                    ],
                  ),
                ),
              ),
              Image.asset(
                'assets/images/ocin_mascot.png',
                height: 64,
                fit: BoxFit.contain,
              ),
              Positioned(
                right: 0,
                bottom: 2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: OcinColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: color.withValues(alpha: 0.75),
                      width: 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 13, color: color),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GlassPanel(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            tint: color,
            borderColor: color.withValues(alpha: 0.28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'OCIN',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 9.5,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: OcinColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Header ruang observatorium: tombol menu, judul, dan subjudul.
class ObservatoryHeader extends StatelessWidget {
  final Widget? leading;
  final String kicker;
  final String title;
  final String subtitle;
  final SkyMood mood;

  const ObservatoryHeader({
    super.key,
    this.leading,
    required this.kicker,
    required this.title,
    required this.subtitle,
    this.mood = SkyMood.night,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null)
          Padding(padding: const EdgeInsets.only(top: 2), child: leading!),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: leading == null ? 0 : 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 12, height: 2, color: mood.accent),
                    const SizedBox(width: 7),
                    Expanded(
                      child: HudLabel(
                        kicker,
                        color: mood.accent,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(fontSize: 31, height: 1.05),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontSize: 12.5, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StarsPainter extends CustomPainter {
  final int seed;
  final int count;
  final Color tint;

  const _StarsPainter({
    required this.seed,
    this.count = 46,
    this.tint = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final dot = Paint();
    final glint = Paint()
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.9;
      final big = random.nextDouble() > 0.88;
      final radius = big ? 1.5 : 0.65 + random.nextDouble() * 0.65;
      dot.color = (big ? tint : Colors.white).withValues(
        alpha: 0.25 + random.nextDouble() * 0.65,
      );
      canvas.drawCircle(Offset(x, y), radius, dot);
      if (big) {
        glint.color = Colors.white.withValues(alpha: 0.35);
        canvas.drawLine(Offset(x - 4, y), Offset(x + 4, y), glint);
        canvas.drawLine(Offset(x, y - 4), Offset(x, y + 4), glint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarsPainter oldDelegate) =>
      oldDelegate.seed != seed ||
      oldDelegate.count != count ||
      oldDelegate.tint != tint;
}

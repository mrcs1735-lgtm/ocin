import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/ocin_sidebar.dart';

/// Beranda cozy: hanya maskot Ocin di tengah latar kabin pesawat.
/// Saat baru dibuka, Ocin menyapa lewat bubble text yang lalu menghilang.
class HomeScreen extends StatefulWidget {
  final PreferencesService prefs;
  final VoidCallback onOpenMenu;
  final VoidCallback onOpenChat;

  const HomeScreen({
    super.key,
    required this.prefs,
    required this.onOpenMenu,
    required this.onOpenChat,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _bubbleDuration = Duration(seconds: 8);

  bool _showBubble = true;
  Timer? _bubbleTimer;

  @override
  void initState() {
    super.initState();
    _bubbleTimer = Timer(_bubbleDuration, () {
      if (!mounted) return;
      setState(() => _showBubble = false);
    });
  }

  @override
  void dispose() {
    _bubbleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned.fill(child: IgnorePointer(child: _LivingWorld())),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.85, end: 1).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutBack,
                            ),
                          ),
                          child: child,
                        ),
                      ),
                      child: _showBubble
                          ? const _SpeechBubble(
                              key: ValueKey('ocin-bubble'),
                              message: 'Hai! Aku Ocin. Ketuk aku kalau mau ngobrol ya!',
                            )
                          : const SizedBox(
                              key: ValueKey('ocin-bubble-hidden'),
                              height: 24,
                            ),
                    ),
                    _MascotStage(onTap: widget.onOpenChat),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: SidebarMenuButton(
                key: const Key('open-sidebar'),
                onTap: widget.onOpenMenu,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bubble ucapan Ocin dengan ekor kecil menunjuk ke maskot.
class _SpeechBubble extends StatelessWidget {
  final String message;

  const _SpeechBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 260),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: OcinColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: OcinColors.amber.withValues(alpha: 0.5),
                width: 1.5,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: OcinColors.ink,
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -1),
            child: Transform.rotate(
              angle: 0.7854,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: OcinColors.surface,
                  border: Border(
                    right: BorderSide(
                      color: OcinColors.amber.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                    bottom: BorderSide(
                      color: OcinColors.amber.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Maskot Ocin dengan animasi masuk lembut dan pendar hangat.
class _MascotStage extends StatefulWidget {
  final VoidCallback onTap;

  const _MascotStage({required this.onTap});

  @override
  State<_MascotStage> createState() => _MascotStageState();
}

class _MascotStageState extends State<_MascotStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _breathTimer;
  bool _breath = false;

  @override
  void initState() {
    super.initState();
    // Napas pelan supaya Ocin terasa hidup tanpa bergerak terbang.
    _breathTimer = Timer.periodic(const Duration(milliseconds: 2200), (_) {
      if (!mounted) return;
      setState(() => _breath = !_breath);
    });
    // Animasi masuk sekali saja (bukan berulang) agar tampilan tenang
    // dan tetap nyaman diuji.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = Curves.easeOutCubic.transform(_controller.value);
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset.zero,
              child: Transform.scale(
                scale: 0.9 + 0.1 * t,
                child: AnimatedScale(
                  scale: _breath ? 1.02 : 1.0,
                  duration: const Duration(milliseconds: 2000),
                  curve: Curves.easeInOut,
                  child: SizedBox(
                    width: 340,
                    height: 360,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 330,
                          height: 330,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                OcinColors.amber.withValues(alpha: 0.22),
                                OcinColors.amber.withValues(alpha: 0.05),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.55, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          child: Container(
                            width: 180,
                            height: 26,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              gradient: RadialGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.38),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 320, child: _BlinkingMascot()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Elemen ambient: kunang-kunang lembut dan pendar lampu hangat.
/// Digerakkan timer (bukan animasi berulang terus-menerus) supaya
/// tampilan tetap tenang dan mudah diuji.
class _LivingWorld extends StatefulWidget {
  const _LivingWorld();

  @override
  State<_LivingWorld> createState() => _LivingWorldState();
}

class _Firefly {
  final double dx;
  final double dy;
  final double size;
  final Color color;
  final int offset;

  const _Firefly(this.dx, this.dy, this.size, this.color, this.offset);
}

class _LivingWorldState extends State<_LivingWorld> {
  static const _tick = Duration(milliseconds: 2400);

  static const _flies = [
    _Firefly(0.10, 0.20, 5, OcinColors.amber, 0),
    _Firefly(0.85, 0.14, 4, OcinColors.mint, 1),
    _Firefly(0.18, 0.62, 4, OcinColors.peach, 2),
    _Firefly(0.90, 0.55, 6, OcinColors.amber, 0),
    _Firefly(0.75, 0.78, 4, OcinColors.lilac, 1),
    _Firefly(0.08, 0.84, 5, OcinColors.mint, 2),
    _Firefly(0.55, 0.10, 3, OcinColors.lilac, 1),
    _Firefly(0.40, 0.88, 4, OcinColors.peach, 0),
  ];

  Timer? _timer;
  int _phase = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_tick, (_) {
      if (!mounted) return;
      setState(() => _phase++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          children: [
            Positioned(
              top: -60,
              left: -40,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 1800),
                opacity: _phase.isEven ? 0.55 : 0.3,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        OcinColors.amber.withValues(alpha: 0.16),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: -50,
              right: -50,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 1800),
                opacity: _phase.isOdd ? 0.5 : 0.25,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        OcinColors.mint.withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            for (final fly in _flies)
              Positioned(
                left: fly.dx * w,
                top: fly.dy * h,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 1600),
                  opacity: (_phase + fly.offset) % 3 == 0 ? 0.9 : 0.2,
                  child: Container(
                    width: fly.size,
                    height: fly.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fly.color,
                      boxShadow: [
                        BoxShadow(
                          color: fly.color.withValues(alpha: 0.7),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Maskot yang berkedip: kelopak mata digambar di atas gambar statis.
class _BlinkingMascot extends StatefulWidget {
  const _BlinkingMascot();

  @override
  State<_BlinkingMascot> createState() => _BlinkingMascotState();
}

class _BlinkingMascotState extends State<_BlinkingMascot> {
  static const _interval = Duration(seconds: 4);
  static const _blinkDuration = Duration(milliseconds: 150);

  Timer? _timer;
  Timer? _closeTimer;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_interval, (_) {
      if (!mounted) return;
      setState(() => _closed = true);
      _closeTimer?.cancel();
      _closeTimer = Timer(_blinkDuration, () {
        if (!mounted) return;
        setState(() => _closed = false);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _closeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1243 / 1266,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/ocin_mascot.png',
            key: const Key('home-mascot'),
            fit: BoxFit.fill,
          ),
          if (_closed)
            const IgnorePointer(child: CustomPaint(painter: _BlinkPainter())),
        ],
      ),
    );
  }
}

/// Menggambar kelopak mata di posisi mata Ocin (koordinat ternormalisasi).
class _BlinkPainter extends CustomPainter {
  const _BlinkPainter();

  // Posisi mata hasil analisis gambar maskot (relatif 0..1).
  static const _eyes = [Offset(0.399, 0.342), Offset(0.611, 0.342)];

  @override
  void paint(Canvas canvas, Size size) {
    final fur = Paint()..color = const Color(0xFFD5C6C2);
    final lid = Paint()
      ..color = const Color(0xFF3C2A2E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.007
      ..strokeCap = StrokeCap.round;

    for (final eye in _eyes) {
      final center = Offset(eye.dx * size.width, eye.dy * size.height);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: size.width * 0.080,
          height: size.height * 0.086,
        ),
        fur,
      );
      final path = Path()
        ..moveTo(center.dx - size.width * 0.028, center.dy)
        ..quadraticBezierTo(
          center.dx,
          center.dy + size.height * 0.018,
          center.dx + size.width * 0.028,
          center.dy,
        );
      canvas.drawPath(path, lid);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

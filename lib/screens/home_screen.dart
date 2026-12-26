import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../services/motion_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/ocin_sidebar.dart';

/// Beranda cozy: hanya maskot Ocin di tengah latar kabin pesawat.
/// Saat baru dibuka, Ocin menyapa lewat bubble text yang lalu menghilang.
class HomeScreen extends StatefulWidget {
  final PreferencesService prefs;
  final VoidCallback onOpenMenu;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenShop;

  const HomeScreen({
    super.key,
    required this.prefs,
    required this.onOpenMenu,
    required this.onOpenChat,
    required this.onOpenNotifications,
    required this.onOpenShop,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _bubbleDuration = Duration(seconds: 8);

  static const _greetings = [
    'Hai! Aku Ocin. Ketuk aku kalau mau ngobrol ya!',
    'Eh, kamu balik lagi! Mau jelajah bintang bareng?',
    'Langit malam ini cerah banget. Penasaran ada apa di atas?',
    'Aku di sini kalau kamu butuh teman ngobrol soal semesta!',
    'Ketuk aku lagi ya, aku suka ngobrol soal langit!',
  ];

  int _greetingIndex = 0;
  bool _showBubble = true;
  Timer? _bubbleTimer;

  @override
  void initState() {
    super.initState();
    MotionService.instance.start();
    _scheduleBubbleHide();
  }

  void _scheduleBubbleHide() {
    _bubbleTimer?.cancel();
    _bubbleTimer = Timer(_bubbleDuration, () {
      if (!mounted) return;
      setState(() => _showBubble = false);
    });
  }

  /// Ocin bereaksi tiap disentuh: memantul dan berganti sapaan.
  void _handleMascotTap() {
    setState(() {
      _greetingIndex = (_greetingIndex + 1) % _greetings.length;
      _showBubble = true;
    });
    _scheduleBubbleHide();
  }

  @override
  void dispose() {
    _bubbleTimer?.cancel();
    MotionService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final insets = EdgeInsets.fromLTRB(
      media.padding.left,
      media.padding.top,
      media.padding.right,
      media.padding.bottom,
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: _LivingWorld(
                prefs: widget.prefs,
                screenSize: media.size,
                insets: insets,
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.86, end: 1).animate(
                              CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutBack,
                              ),
                            ),
                            child: SlideTransition(
                              position:
                                  Tween<Offset>(
                                    begin: const Offset(0, 0.08),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                              child: child,
                            ),
                          ),
                        ),
                        child: _showBubble
                            ? _SpeechBubble(
                                key: ValueKey('ocin-bubble-$_greetingIndex'),
                                message: _greetings[_greetingIndex],
                                onTap: widget.onOpenChat,
                              )
                            : const SizedBox(
                                key: ValueKey('ocin-bubble-hidden'),
                                height: 24,
                              ),
                      ),
                      _MascotStage(onTap: _handleMascotTap),
                    ],
                  ),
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
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HomeTopButton(
                    key: const Key('home-notifications'),
                    icon: Icons.notifications_none_rounded,
                    tooltip: 'Notifikasi',
                    onTap: widget.onOpenNotifications,
                  ),
                  const SizedBox(width: 6),
                  _StarBalanceChip(
                    key: const Key('home-stars'),
                    prefs: widget.prefs,
                    onTap: widget.onOpenShop,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol kaca kecil di pojok kanan atas beranda.
class _HomeTopButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HomeTopButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: OcinColors.surface.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Icon(icon, color: OcinColors.ink, size: 21),
        ),
      ),
    );
  }
}

/// Pil saldo bintang di pojok kanan atas; mengetuknya membuka Shop
/// untuk menukar bintang.
class _StarBalanceChip extends StatelessWidget {
  final PreferencesService prefs;
  final VoidCallback onTap;

  const _StarBalanceChip({super.key, required this.prefs, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Bintang untuk ditukar di Shop',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 42,
          padding: const EdgeInsets.only(left: 9, right: 12),
          decoration: BoxDecoration(
            color: OcinColors.surface.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: OcinColors.amber.withValues(alpha: 0.42),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: OcinColors.amber.withValues(alpha: 0.18),
                  border: Border.all(
                    color: OcinColors.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: OcinColors.amber,
                  size: 17,
                ),
              ),
              const SizedBox(width: 6),
              ListenableBuilder(
                listenable: prefs,
                builder: (context, _) => Text(
                  '${prefs.starBalance}',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: OcinColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bubble ucapan Ocin dengan ekor kecil menunjuk ke maskot.
/// Bisa diketuk untuk langsung membuka ruang obrolan.
class _SpeechBubble extends StatelessWidget {
  final String message;
  final VoidCallback onTap;

  const _SpeechBubble({super.key, required this.message, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            key: const Key('ocin-bubble-tap'),
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 268),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF333F55), Color(0xFF262F41)],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: OcinColors.amber.withValues(alpha: 0.55),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.42),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: OcinColors.amber.withValues(alpha: 0.14),
                    blurRadius: 24,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: OcinColors.amber.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: OcinColors.amber.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Text(
                      'OCIN',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 9.5,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                        color: OcinColors.amber,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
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
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 12,
                        color: OcinColors.amber.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Ketuk untuk ngobrol',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: OcinColors.ink.withValues(alpha: 0.62),
                        ),
                      ),
                    ],
                  ),
                ],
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
                  color: const Color(0xFF262F41),
                  border: Border(
                    right: BorderSide(
                      color: OcinColors.amber.withValues(alpha: 0.55),
                      width: 1.4,
                    ),
                    bottom: BorderSide(
                      color: OcinColors.amber.withValues(alpha: 0.55),
                      width: 1.4,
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

/// Panggung Ocin: pendar dua arah, pendar lantai, bayangan kontak,
/// reaksi sentuhan (kepala senang / perut goyang), lampu setelan berkedip,
/// dan parallax lembut mengikuti kemiringan perangkat.
class _MascotStage extends StatefulWidget {
  final VoidCallback onTap;

  const _MascotStage({required this.onTap});

  @override
  State<_MascotStage> createState() => _MascotStageState();
}

class _MascotStageState extends State<_MascotStage>
    with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _bounce;
  late final AnimationController _wobble;
  Timer? _breathTimer;
  Timer? _poseTimer;
  bool _breath = false;
  int _pose = 0; // 0 normal, 1 kepala senang, 2 perut goyang.
  double _rubDistance = 0;
  bool _rubTriggered = false;

  @override
  void initState() {
    super.initState();
    // Napas pelan dan kontinu supaya Ocin terasa hidup tanpa bergerak terbang.
    _breathTimer = Timer.periodic(const Duration(milliseconds: 3000), (_) {
      if (!mounted) return;
      setState(() => _breath = !_breath);
    });
    // Animasi masuk sekali saja (bukan berulang) agar tampilan tenang
    // dan tetap nyaman diuji.
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    // Pantulan halus saat kepala Ocin disentuh.
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    // Goyangan kenyal saat perut Ocin ditepuk.
    _wobble = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  /// Kurva pantulan kepala yang mulus (satu kurva sinus teredam, tanpa
  /// patahan kecepatan seperti tween bertahap).
  double get _bounceScaleValue {
    final t = _bounce.value;
    final poke = math.sin(math.pi * t);
    return 1 + 0.068 * poke * (1 - 0.25 * t);
  }

  double get _bounceAngleValue {
    final t = _bounce.value;
    return 0.045 * math.sin(2 * math.pi * t) * math.exp(-1.8 * t);
  }

  /// Kurva goyangan perut: kenyal kiri-kanan dengan redaman halus.
  double get _wobbleAngleValue {
    final t = _wobble.value;
    return 0.09 * math.sin(3 * math.pi * t) * math.exp(-2.1 * t);
  }

  double get _wobbleScaleValue {
    final t = _wobble.value;
    return 1 + 0.022 * math.sin(2 * math.pi * t) * math.exp(-1.6 * t);
  }

  bool _isHead(Offset local) => local.dy < 200;

  void _setPose(int pose, Duration resetAfter) {
    _poseTimer?.cancel();
    setState(() => _pose = pose);
    _poseTimer = Timer(resetAfter, () {
      if (!mounted) return;
      setState(() => _pose = 0);
    });
  }

  void _reactHead({bool pet = false}) {
    _bounce.forward(from: 0);
    _setPose(1, const Duration(milliseconds: 1300));
    if (!pet) widget.onTap();
  }

  void _reactBelly() {
    _wobble.forward(from: 0);
    _setPose(2, const Duration(milliseconds: 950));
    widget.onTap();
  }

  void _handleTapUp(TapUpDetails details) {
    if (_isHead(details.localPosition)) {
      _reactHead();
    } else {
      _reactBelly();
    }
  }

  void _handlePanStart(DragStartDetails details) {
    _rubDistance = 0;
    _rubTriggered = false;
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (!_isHead(details.localPosition)) return;
    _rubDistance += details.delta.dx.abs() + details.delta.dy.abs();
    if (_rubDistance > 28 && !_rubTriggered) {
      _rubTriggered = true;
      _reactHead(pet: true);
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    _rubDistance = 0;
    _rubTriggered = false;
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    _poseTimer?.cancel();
    _intro.dispose();
    _bounce.dispose();
    _wobble.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Offset>(
      valueListenable: MotionService.instance.tilt,
      builder: (context, tilt, _) {
        return GestureDetector(
          key: const Key('home-mascot-tap'),
          behavior: HitTestBehavior.opaque,
          onTapUp: _handleTapUp,
          onPanStart: _handlePanStart,
          onPanUpdate: _handlePanUpdate,
          onPanEnd: _handlePanEnd,
          onPanCancel: () {
            _rubDistance = 0;
            _rubTriggered = false;
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([_intro, _bounce, _wobble]),
            builder: (context, _) {
              final t = Curves.easeOutCubic.transform(_intro.value);
              return Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(-tilt.dx * 4, 14 * (1 - t) + tilt.dy * 3),
                  child: Transform.scale(
                    scale:
                        (0.9 + 0.1 * t) * _bounceScaleValue * _wobbleScaleValue,
                    child: Transform.rotate(
                      angle: _bounceAngleValue + _wobbleAngleValue,
                      child: AnimatedScale(
                        scale: _breath ? 1.018 : 1.0,
                        duration: const Duration(milliseconds: 1800),
                        curve: Curves.easeInOutSine,
                        child: SizedBox(
                          width: 340,
                          height: 360,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Penanda pose untuk pengujian tanpa
                              // membangun ulang pohon maskot.
                              SizedBox.shrink(
                                key: ValueKey('mascot-pose-$_pose'),
                              ),
                              // Pendar utama di belakang Ocin.
                              Container(
                                width: 330,
                                height: 330,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      const Color(0xFFF6D9A8)
                                          .withValues(alpha: 0.26),
                                      const Color(0xFFC7A6F5)
                                          .withValues(alpha: 0.09),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.56, 1.0],
                                  ),
                                ),
                              ),
                              // Cahaya hangat dari lampu kabin kiri-atas.
                              Positioned(
                                top: 6,
                                left: 0,
                                child: Container(
                                  width: 190,
                                  height: 190,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        const Color(0xFFFFD9A0)
                                            .withValues(alpha: 0.22),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              // Rim light lavender dari arah jendela kanan.
                              Positioned(
                                top: 22,
                                right: -6,
                                child: Container(
                                  width: 180,
                                  height: 220,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        const Color(0xFFB9A7FF)
                                            .withValues(alpha: 0.2),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              // Pendar lantai hangat berbentuk elips.
                              Positioned(
                                bottom: 8,
                                child: Container(
                                  width: 280,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: RadialGradient(
                                      colors: [
                                        const Color(0xFFFFD59A)
                                            .withValues(alpha: 0.24),
                                        const Color(0xFFC7A6F5)
                                            .withValues(alpha: 0.07),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 0.55, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              // Bayangan kontak lembut: dua lapis agar Ocin
                              // terasa benar-benar duduk di lantai kabin.
                              Positioned(
                                bottom: 16,
                                child: Container(
                                  width: 232,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.black.withValues(alpha: 0.48),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 24,
                                child: Container(
                                  width: 152,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.black.withValues(alpha: 0.58),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 320,
                                child: _BlinkingMascot(happy: _pose == 1),
                              ),
                              // Lampu kecil di sisi helm yang berkedip pelan.
                              Positioned(
                                top: 166,
                                right: 52,
                                child: IgnorePointer(
                                  child: AnimatedOpacity(
                                    key: const Key('mascot-suit-light'),
                                    duration: const Duration(
                                      milliseconds: 1400,
                                    ),
                                    curve: Curves.easeInOutSine,
                                    opacity: _breath ? 0.95 : 0.32,
                                    child: Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFF8CEBFF),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF8CEBFF)
                                                .withValues(alpha: 0.85),
                                            blurRadius: 8,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Elemen ambient: berkas cahaya, pendar lampu, vignette, jendela langit
/// yang berkelip dengan meteor sesekali, debu, dan kunang-kunang terbatas
/// di sekitar Ocin. Digerakkan timer (bukan animasi berulang terus-menerus)
/// supaya tampilan tetap tenang dan mudah diuji.
class _LivingWorld extends StatefulWidget {
  final PreferencesService prefs;
  final Size screenSize;
  final EdgeInsets insets;

  const _LivingWorld({
    required this.prefs,
    required this.screenSize,
    required this.insets,
  });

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

class _DustMote {
  final double dx;
  final double dy;
  final double size;
  final double driftX;
  final double driftY;
  final double opacity;
  final int offset;

  const _DustMote(
    this.dx,
    this.dy,
    this.size,
    this.driftX,
    this.driftY,
    this.opacity,
    this.offset,
  );
}

/// Memetakan elips jendela pada gambar latar kabin (1024x1536, BoxFit.cover)
/// ke koordinat lokal beranda (di dalam SafeArea).
Rect _cabinWindowRect(Size screenSize, EdgeInsets insets) {
  const srcW = 1024.0;
  const srcH = 1536.0;
  final scale = math.max(screenSize.width / srcW, screenSize.height / srcH);
  final offX = (screenSize.width - srcW * scale) / 2;
  final offY = (screenSize.height - srcH * scale) / 2;
  const center = Offset(0.586, 0.392);
  const radius = Size(0.205, 0.17);
  final cx = offX + center.dx * srcW * scale - insets.left;
  final cy = offY + center.dy * srcH * scale - insets.top;
  final rx = radius.width * srcW * scale;
  final ry = radius.height * srcH * scale;
  return Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);
}

class _LivingWorldState extends State<_LivingWorld> {
  static const _tick = Duration(milliseconds: 3000);

  static const _flies = [
    _Firefly(0.14, 0.66, 5, OcinColors.amber, 0),
    _Firefly(0.85, 0.62, 4, OcinColors.mint, 1),
    _Firefly(0.22, 0.80, 4, OcinColors.peach, 2),
    _Firefly(0.80, 0.79, 5, OcinColors.amber, 0),
  ];

  static const _motes = [
    _DustMote(0.08, 0.16, 2.4, 8, 10, 0.38, 0),
    _DustMote(0.14, 0.27, 1.8, -6, 12, 0.28, 1),
    _DustMote(0.20, 0.38, 2.8, 7, 8, 0.34, 2),
    _DustMote(0.10, 0.48, 1.6, -5, 10, 0.24, 0),
    _DustMote(0.26, 0.22, 2.0, 9, 9, 0.3, 1),
    _DustMote(0.30, 0.52, 2.2, -7, 8, 0.26, 2),
    _DustMote(0.17, 0.60, 1.6, 6, 11, 0.22, 1),
    _DustMote(0.33, 0.34, 1.5, 5, 7, 0.25, 0),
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
    final windowRect = _cabinWindowRect(widget.screenSize, widget.insets);
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final even = _phase.isEven;
        return Stack(
          children: [
            // Berkas cahaya hangat miring dari lampu kabin kiri-atas.
            Positioned(
              top: -90,
              left: -80,
              width: 230,
              height: h * 0.9,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: 0.42,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x1FFFE2B4),
                          Color(0x0AFFE2B4),
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Pendar lampu kabin kiri-atas.
            Positioned(
              top: -60,
              left: -40,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 1800),
                  opacity: even ? 0.55 : 0.3,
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
            ),
            // Pendar lavender dari jendela kanan.
            Positioned(
              top: h * 0.2,
              right: -40,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 1800),
                  opacity: even ? 0.32 : 0.6,
                  child: Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF9C8CF0).withValues(alpha: 0.16),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Vignette: pojok layar digelapkan halus, fokus ke Ocin.
            const Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, 0.26),
                      radius: 1.02,
                      colors: [
                        Colors.transparent,
                        Color(0x14000000),
                        Color(0x8A050810),
                      ],
                      stops: [0.0, 0.56, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            // Jendela langit: berkelip, bisa diketuk, dan ikut parallax.
            Positioned.fill(
              child: ValueListenableBuilder<Offset>(
                valueListenable: MotionService.instance.tilt,
                builder: (context, tilt, _) => Transform.translate(
                  offset: Offset(-tilt.dx * 6, tilt.dy * 5),
                  child: _WindowSky(phase: _phase, windowRect: windowRect),
                ),
              ),
            ),
            // Debu dan kunang-kunang melayang dengan parallax lebih kuat.
            Positioned.fill(
              child: IgnorePointer(
                child: ValueListenableBuilder<Offset>(
                  valueListenable: MotionService.instance.tilt,
                  builder: (context, tilt, _) => Transform.translate(
                    offset: Offset(-tilt.dx * 9, tilt.dy * 7),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final mote in _motes)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 1600),
                            curve: Curves.easeInOut,
                            left: (mote.dx * w) + (even ? mote.driftX : 0),
                            top: (mote.dy * h) + (even ? mote.driftY : 0),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 1600),
                              curve: Curves.easeInOut,
                              opacity: (even ^ (mote.offset.isEven))
                                  ? mote.opacity
                                  : mote.opacity * 0.45,
                              child: Container(
                                width: mote.size,
                                height: mote.size,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFFFE8C4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFFD9A0)
                                          .withValues(alpha: 0.5),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        for (final fly in _flies)
                          Positioned(
                            left: fly.dx * w,
                            top: fly.dy * h,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 1400),
                              opacity: (_phase + fly.offset) % 3 == 0
                                  ? 0.9
                                  : 0.22,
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
                    ),
                  ),
                ),
              ),
            ),
            // Stiker kertas streak/XP di bingkai jendela.
            Positioned.fill(
              child: IgnorePointer(
                child: _SkyTag(prefs: widget.prefs, windowRect: windowRect),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Stiker kertas kecil bergaya washi tape yang ditempel rapi di lengkung
/// atas bingkai jendela, berisi streak/XP dan menyatu dengan kabin.
class _SkyTag extends StatelessWidget {
  final PreferencesService prefs;
  final Rect windowRect;

  const _SkyTag({required this.prefs, required this.windowRect});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: windowRect.top - 31,
          left: windowRect.left,
          width: windowRect.width,
          child: Center(
            child: Transform.rotate(
              angle: -0.025,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    key: const Key('home-sky-tag'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF7E8CA), Color(0xFFEBD4A8)],
                      ),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFF9A6B2F).withValues(alpha: 0.5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.34),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListenableBuilder(
                      listenable: prefs,
                      builder: (context, _) {
                        final xp = prefs.quizXp;
                        final streak = prefs.quizStreak;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 13,
                              color: Color(0xFF8A5A1E),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$xp XP',
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF5C3A12),
                              ),
                            ),
                            if (streak > 0) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 1,
                                height: 10,
                                color: const Color(0xFF9A6B2F)
                                    .withValues(alpha: 0.4),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 13,
                                color: Color(0xFFC4572A),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '$streak hari',
                                style: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF7A3B16),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  // Pita washi tape menahan ujung kiri atas stiker.
                  Positioned(
                    left: 9,
                    top: -7,
                    child: Transform.rotate(
                      angle: -0.16,
                      child: Container(
                        width: 38,
                        height: 11,
                        decoration: BoxDecoration(
                          color: const Color(0xB3F2B8A0),
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(
                            color: const Color(0x66FFFFFF),
                            width: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SkyStar {
  final double dx;
  final double dy;
  final double size;
  final int offset;
  final double depth;
  final bool sparkle;

  const _SkyStar(
    this.dx,
    this.dy,
    this.size,
    this.offset, {
    this.depth = 0.3,
    this.sparkle = false,
  });
}

/// Lapisan langit di dalam jendela kabin. Bulan diam di tempat, sedangkan
/// bintang-bintang melayang sangat pelan mengikuti arah gerak kabin agar
/// terasa seperti roket sedang mengelilingi luar angkasa dengan tenang.
class _WindowSky extends StatefulWidget {
  final int phase;
  final Rect windowRect;

  const _WindowSky({required this.phase, required this.windowRect});

  @override
  State<_WindowSky> createState() => _WindowSkyState();
}

class _WindowSkyState extends State<_WindowSky> with TickerProviderStateMixin {
  // Posisi relatif di dalam elips jendela (0..1), depth 0 = jauh, 1 = dekat.
  static const _stars = [
    _SkyStar(0.26, 0.22, 2.0, 0, depth: 0.15),
    _SkyStar(0.46, 0.14, 1.5, 2, depth: 0.05),
    _SkyStar(0.64, 0.26, 2.2, 1, depth: 0.35),
    _SkyStar(0.80, 0.18, 1.6, 3, depth: 0.1),
    _SkyStar(0.34, 0.42, 1.5, 1, depth: 0.2),
    _SkyStar(0.56, 0.38, 1.8, 0, depth: 0.45),
    _SkyStar(0.72, 0.46, 1.4, 2, depth: 0.1),
    _SkyStar(0.22, 0.58, 1.6, 3, depth: 0.3),
    _SkyStar(0.44, 0.62, 2.0, 2, depth: 0.55),
    _SkyStar(0.66, 0.68, 1.5, 0, depth: 0.2),
    _SkyStar(0.80, 0.56, 1.7, 1, depth: 0.65),
    _SkyStar(0.30, 0.78, 1.4, 0, depth: 0.25),
    _SkyStar(0.52, 0.82, 1.6, 3, depth: 0.4),
    _SkyStar(0.18, 0.36, 1.2, 1, depth: 0.0),
    _SkyStar(0.62, 0.56, 1.3, 3, depth: 0.35),
    _SkyStar(0.40, 0.70, 1.2, 1, depth: 0.15),
    _SkyStar(0.76, 0.34, 1.3, 0, depth: 0.5),
    _SkyStar(0.48, 0.24, 1.2, 2, depth: 0.6),
    _SkyStar(0.28, 0.48, 1.4, 2, depth: 0.75),
    _SkyStar(0.58, 0.74, 1.3, 2, depth: 0.7),
    // Beberapa bintang utama digambar sebagai kilau empat sisi.
    _SkyStar(0.38, 0.28, 12, 0, depth: 0.25, sparkle: true),
    _SkyStar(0.70, 0.36, 9, 2, depth: 0.4, sparkle: true),
    _SkyStar(0.50, 0.54, 7, 1, depth: 0.55, sparkle: true),
  ];

  static const _meteorAnim = Duration(milliseconds: 1150);
  static const _satelliteAnim = Duration(milliseconds: 1500);
  // Bintang bergeser satu siklus penuh tiap 3 detik (sangat pelan).
  static const _driftTick = Duration(milliseconds: 16);
  static const _driftStep = 16 / 3000;

  late final AnimationController _meteor;
  late final AnimationController _satellite;
  Timer? _driftTimer;
  final ValueNotifier<double> _driftOffset = ValueNotifier(0);
  double _driftBase = 0;
  int _moonPhase = 0;

  @override
  void initState() {
    super.initState();
    _meteor = AnimationController(vsync: this, duration: _meteorAnim);
    _satellite = AnimationController(vsync: this, duration: _satelliteAnim);
    // Timer (bukan animasi berulang) agar gerakan pelan tetap mulus di
    // perangkat namun widget test tetap bisa `pumpAndSettle`.
    _driftTimer = Timer.periodic(_driftTick, (_) {
      _driftOffset.value = _driftOffset.value + _driftStep;
    });
  }

  @override
  void didUpdateWidget(covariant _WindowSky oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.phase != oldWidget.phase) {
      // Mulai silau bintang yang baru dari posisi gelap-terang saat ini.
      _driftBase = _driftOffset.value;
      // Setiap tiga denyut beranda, satu meteor tipis melintas di jendela.
      if (widget.phase % 3 == 2) {
        _meteor.forward(from: 0);
      }
      // Satelit kecil melintas sesekali di antara meteor.
      if (widget.phase % 4 == 1) {
        _satellite.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _driftTimer?.cancel();
    _driftOffset.dispose();
    _meteor.dispose();
    _satellite.dispose();
    super.dispose();
  }

  void _handleWindowTap() {
    setState(() => _moonPhase = (_moonPhase + 1) % 4);
    _meteor.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final rect = widget.windowRect;
    if (rect.right <= 0 || rect.bottom <= 0) {
      return const SizedBox.shrink();
    }
    final moonSize = (rect.width * 0.16).clamp(20.0, 38.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fromRect(
          rect: rect,
          child: ClipOval(
            child: GestureDetector(
              key: const Key('home-window-tap'),
              behavior: HitTestBehavior.opaque,
              onTap: _handleWindowTap,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Sentuhan biru-lavender yang berkedip halus seperti
                  // pantulan cahaya di kaca jendela.
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeInOut,
                    opacity: widget.phase.isEven ? 0.95 : 0.55,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(0.15, 0.1),
                          radius: 0.95,
                          colors: [Color(0x2A8FA4FF), Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  // Bintang-bintang melayang sangat pelan (dua lapisan
                  // kedalaman) dengan parallax internal tipis.
                  Positioned.fill(
                    child: ValueListenableBuilder<Offset>(
                      valueListenable: MotionService.instance.tilt,
                      builder: (context, tilt, _) => Transform.translate(
                        offset: Offset(tilt.dx * 4, -tilt.dy * 3),
                        child: ValueListenableBuilder<double>(
                          valueListenable: _driftOffset,
                          builder: (context, offset, _) {
                            final twinkle = (offset - _driftBase).clamp(
                              0.0,
                              1.0,
                            );
                            return CustomPaint(
                              painter: _StarfieldPainter(
                                offset: offset,
                                twinkle: twinkle,
                                phase: widget.phase,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _satellite,
                    builder: (context, _) => CustomPaint(
                      painter: _SatellitePainter(progress: _satellite.value),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _meteor,
                    builder: (context, _) => CustomPaint(
                      painter: _MeteorPainter(progress: _meteor.value),
                    ),
                  ),
                  // Bulan diam di langit; fase berubah saat jendela diketuk.
                  Positioned(
                    left: rect.width * 0.62,
                    top: rect.height * 0.12,
                    child: SizedBox(
                      key: ValueKey('moon-phase-$_moonPhase'),
                      width: moonSize,
                      height: moonSize,
                      child: CustomPaint(
                        painter: _MoonPhasePainter(phase: _moonPhase),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Melukis bintang yang bergeser pelan di dalam jendela dan berkelip
/// lembut mengikuti denyut beranda.
class _StarfieldPainter extends CustomPainter {
  final double offset;
  final double twinkle;
  final int phase;

  const _StarfieldPainter({
    required this.offset,
    required this.twinkle,
    required this.phase,
  });

  static double _baseOpacity(int offset, int p) {
    return switch ((p + offset) % 4) {
      0 => 0.95,
      1 => 0.42,
      2 => 0.78,
      _ => 0.26,
    };
  }

  static double _wrap(double value, double extent) {
    final wrapped = value % extent;
    return wrapped < 0 ? wrapped + extent : wrapped;
  }

  void _drawStar(Canvas canvas, Offset center, double size, double alpha) {
    // Lingkaran glow bertingkat tanpa blur agar repaint 60fps tetap ringan.
    canvas.drawCircle(
      center,
      size * 1.15,
      Paint()..color = const Color(0xFFB9C8FF).withValues(alpha: 0.16 * alpha),
    );
    canvas.drawCircle(
      center,
      size * 0.7,
      Paint()..color = const Color(0xFFD6E0FF).withValues(alpha: 0.4 * alpha),
    );
    canvas.drawCircle(
      center,
      size * 0.42,
      Paint()..color = const Color(0xFFF8FAFF).withValues(alpha: alpha),
    );
  }

  void _drawSparkle(Canvas canvas, Offset c, double size, double alpha) {
    final r = size / 2;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.18, c.dy - r * 0.18, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.18, c.dy + r * 0.18, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.18, c.dy + r * 0.18, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.18, c.dy - r * 0.18, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFEFF3FF).withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6),
    );
    canvas.drawCircle(
      c,
      r * 0.34,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shimmer = Curves.easeInOutSine.transform(twinkle.clamp(0.0, 1.0));
    for (final star in _WindowSkyState._stars) {
      // Lapisan dekat bergeser lebih cepat daripada lapisan jauh.
      final shiftX = -(offset * (5.0 + 11.0 * star.depth));
      final shiftY = offset * (2.5 + 4.5 * star.depth);
      final x = _wrap(star.dx * w + shiftX, w);
      final y = _wrap(star.dy * h + shiftY, h);
      final from = _baseOpacity(star.offset, phase);
      final to = _baseOpacity(star.offset, phase + 1);
      final base = ui.lerpDouble(from, to, shimmer) ?? from;
      // Redupkan tipis di dekat tepi kaca agar bintang masuk-keluar halus.
      final edge = math.min(math.min(x, w - x), math.min(y, h - y));
      final fade = (edge / 12.0).clamp(0.0, 1.0);
      final alpha = (base * fade).clamp(0.0, 1.0);
      if (alpha <= 0.01) continue;
      if (star.sparkle) {
        _drawSparkle(canvas, Offset(x, y), star.size, alpha);
      } else {
        _drawStar(canvas, Offset(x, y), star.size, alpha);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) =>
      oldDelegate.offset != offset ||
      oldDelegate.twinkle != twinkle ||
      oldDelegate.phase != phase;
}

/// Bulan kecil dengan fase yang bisa berganti (sabit, separuh, purnama).
class _MoonPhasePainter extends CustomPainter {
  final int phase;

  const _MoonPhasePainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width * 0.34;
    final glowPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x99FFE3A8), Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: r * 1.85));
    canvas.drawCircle(center, r * 1.85, glowPaint);

    final layerRect = Rect.fromCircle(center: center, radius: r * 1.7);
    canvas.saveLayer(layerRect, Paint());
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = const Color(0xFFFFF2D6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3),
    );
    final cut = Paint()..blendMode = BlendMode.clear;
    switch (phase % 4) {
      case 0:
        canvas.drawCircle(center.translate(r * 0.55, -r * 0.18), r * 0.95, cut);
        break;
      case 1:
        canvas.drawRect(
          Rect.fromLTRB(
            center.dx,
            center.dy - r * 1.2,
            center.dx + r * 1.2,
            center.dy + r * 1.2,
          ),
          cut,
        );
        break;
      case 2:
        break;
      case 3:
        canvas.drawCircle(
          center.translate(-r * 0.55, -r * 0.16),
          r * 0.95,
          cut,
        );
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MoonPhasePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/// Satelit kecil yang melintas pelan di jendela sesekali.
class _SatellitePainter extends CustomPainter {
  final double progress;

  const _SatellitePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final opacity = math.sin(math.pi * progress).clamp(0.0, 1.0);
    if (opacity <= 0.01) return;

    final head = Offset(
      size.width * (0.06 + 0.88 * progress),
      size.height * (0.88 - 0.60 * progress),
    );
    final tail = head.translate(size.width * -0.06, size.height * 0.04);
    final shader = ui.Gradient.linear(tail, head, [
      const Color(0x00FFE2B8),
      const Color(0xFFFFE2B8).withValues(alpha: 0.55 * opacity),
    ]);
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..shader = shader
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      head,
      1.9,
      Paint()
        ..color = const Color(0xFFFFF4DC).withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
  }

  @override
  bool shouldRepaint(covariant _SatellitePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Meteor tipis yang melintas diagonal di dalam jendela.
class _MeteorPainter extends CustomPainter {
  final double progress;

  const _MeteorPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final opacity = math.sin(math.pi * progress).clamp(0.0, 1.0);
    if (opacity <= 0.01) return;

    final head = Offset(
      size.width * (0.82 - 0.44 * progress),
      size.height * (0.14 + 0.42 * progress),
    );
    final tail = Offset(
      head.dx + size.width * 0.16,
      head.dy - size.height * 0.13,
    );
    final shader = ui.Gradient.linear(
      tail,
      head,
      [
        const Color(0x00CFE0FF),
        const Color(0xFFCFE0FF).withValues(alpha: 0.75 * opacity),
        const Color(0xFFFFFFFF).withValues(alpha: opacity),
      ],
      const [0.0, 0.72, 1.0],
    );
    final paint = Paint()
      ..shader = shader
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(tail, head, paint);
    canvas.drawCircle(
      head,
      2.6,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
  }

  @override
  bool shouldRepaint(covariant _MeteorPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Maskot yang berkedip dan bisa menampilkan wajah senang saat diusap.
class _BlinkingMascot extends StatefulWidget {
  final bool happy;

  const _BlinkingMascot({this.happy = false});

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
    final showClosed = _closed || widget.happy;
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
          // Kelopak mata muncul/menghilang dengan lembut, termasuk saat
          // Ocin tersenyum setelah diusap.
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: showClosed ? 1 : 0,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeInOut,
              child: CustomPaint(
                key: widget.happy ? const Key('mascot-happy-eyes') : null,
                painter: _BlinkPainter(happy: widget.happy),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menggambar kelopak mata di posisi mata Ocin (koordinat ternormalisasi).
class _BlinkPainter extends CustomPainter {
  final bool happy;

  const _BlinkPainter({this.happy = false});

  // Posisi mata hasil analisis gambar maskot (relatif 0..1).
  static const _eyes = [Offset(0.399, 0.342), Offset(0.611, 0.342)];

  @override
  void paint(Canvas canvas, Size size) {
    final fur = Paint()..color = const Color(0xFFD5C6C2);
    final lid = Paint()
      ..color = const Color(0xFF3C2A2E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * (happy ? 0.009 : 0.007)
      ..strokeCap = StrokeCap.round;

    // Pipi merona kecil saat Ocin senang.
    if (happy) {
      final blush = Paint()
        ..color = const Color(0xFFFF8FA8).withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      for (final fx in [0.285, 0.715]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(fx * size.width, 0.435 * size.height),
            width: size.width * 0.085,
            height: size.height * 0.036,
          ),
          blush,
        );
      }
    }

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
        ..moveTo(
          center.dx - size.width * 0.030,
          center.dy + size.height * 0.004,
        )
        ..quadraticBezierTo(
          center.dx,
          center.dy + (happy ? -size.height * 0.022 : size.height * 0.018),
          center.dx + size.width * 0.030,
          center.dy + size.height * 0.004,
        );
      canvas.drawPath(path, lid);
    }
  }

  @override
  bool shouldRepaint(covariant _BlinkPainter oldDelegate) =>
      oldDelegate.happy != happy;
}

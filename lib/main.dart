import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/lessons.dart';
import 'data/quizzes.dart';
import 'models/lesson.dart';
import 'screens/achievements_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_detail_screen.dart';
import 'screens/lessons_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/simple_info_screen.dart';
import 'services/account_service.dart';
import 'services/gamification_service.dart';
import 'services/motion_service.dart';
import 'services/preferences_service.dart';
import 'theme/ocin_theme.dart';
import 'widgets/cute_bottom_nav.dart';
import 'widgets/observatory.dart';
import 'widgets/ocin_sidebar.dart';

/// Sementara aktif agar semua fitur premium bisa dicek setelah instalasi.
/// Ubah ke `false` untuk kembali ke alur gratis/premium normal.
const bool kUnlockPremiumForReview = true;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await PreferencesService.load();
  if (kUnlockPremiumForReview) {
    await prefs.applyReviewUnlockOnce();
  }
  final accounts = LocalAccountService(prefs.storage);
  runApp(OcinApp(prefs: prefs, accounts: accounts));
}

class OcinApp extends StatefulWidget {
  final PreferencesService prefs;
  final AccountService accounts;

  OcinApp({super.key, required this.prefs, AccountService? accounts})
    : accounts = accounts ?? LocalAccountService(prefs.storage);

  @override
  State<OcinApp> createState() => _OcinAppState();
}

class _OcinAppState extends State<OcinApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tab = 0;
  String? _chatSeed;
  int _chatSeedVersion = 0;
  late final Listenable _changes;

  @override
  void initState() {
    super.initState();
    _changes = Listenable.merge([widget.prefs, widget.accounts.currentAccount]);
  }

  void _showSnack(String message) {
    _messengerKey.currentState?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setTextScale(double value) => widget.prefs.setTextScale(value);

  /// Akun lokal dipakai sebagai nama sapaan. Saat nanti ganti cloud,
  /// cukup panggil ini dari implementasi akun baru.
  void _onAccountChanged() {
    final account = widget.accounts.account;
    if (account != null) {
      unawaited(widget.prefs.setUserName(account.name));
    }
    if (!mounted) return;
    setState(() {});
  }

  void _openSidebar() => _scaffoldKey.currentState?.openDrawer();

  void _openSettings() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          prefs: widget.prefs,
          accounts: widget.accounts,
          onTextScaleChanged: _setTextScale,
          onNameChanged: () => setState(() {}),
          onPremiumChanged: () => setState(() {}),
          onAccountChanged: _onAccountChanged,
          onReset: _resetDemo,
        ),
      ),
    );
  }

  void _openChat({String? seed}) {
    _chatSeed = seed;
    _chatSeedVersion++;
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          key: ValueKey(_chatSeedVersion),
          prefs: widget.prefs,
          onPremium: _showPremium,
          onOpenLesson: _openLessonById,
          seed: _chatSeed,
        ),
      ),
    );
  }

  void _openNotifications() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => const SimpleInfoScreen(
          title: 'Notifikasi',
          icon: Icons.notifications_none_rounded,
          mood: SkyMood.night,
          kicker: 'JENDELA 04 · KABAR LANGIT',
          subtitle: 'Belum ada notifikasi baru',
          message: 'Nanti notifikasi misi, pengingat belajar, dan kabar astronomi akan muncul di sini.',
          ocinMessage: 'Belum ada kabar baru. Aku akan langsung memberi tahu kalau ada fenomena langit seru!',
          backgroundAsset: 'assets/images/cozy_cabin_bg.png',
          showPortal: false,
        ),
      ),
    );
  }

  void _openAchievements() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => AchievementsScreen(prefs: widget.prefs),
      ),
    );
  }

  void _openShop() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => const SimpleInfoScreen(
          title: 'Shop',
          icon: Icons.storefront_rounded,
          mood: SkyMood.warm,
          kicker: 'DEK BELANJA · SEGERA HADIR',
          subtitle: 'Segera hadir',
          message: 'Di sini nanti kamu bisa menukar bintang untuk item lucu dan membuka kunci spesial.',
          ocinMessage: 'Koleksi bintangmu akan ditukar dengan item lucu di dek ini. Tunggu ya!',
        ),
      ),
    );
  }

  void _openDailyQuest() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => const SimpleInfoScreen(
          title: 'Daily Quest',
          icon: Icons.task_alt_rounded,
          mood: SkyMood.dawn,
          kicker: 'PAPAN MISI · SEGERA HADIR',
          subtitle: 'Misi harian segera hadir',
          message: 'Selesaikan misi harian untuk dapat XP dan bintang tambahan. Fitur ini sedang disiapkan.',
          ocinMessage: 'Papan misi harian sedang aku tulis. Nanti ada tantangan kecil tiap hari untukmu!',
        ),
      ),
    );
  }

  void _openLesson(Lesson lesson) {
    unawaited(widget.prefs.setLastLesson(lesson.id));
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => LessonDetailScreen(
          lesson: lesson,
          onAskOcin: (question) {
            _navigatorKey.currentState?.pop();
            _openChat(seed: question);
          },
          onComplete: () async {
            final before = GamificationService.unlockedIds(widget.prefs);
            await widget.prefs.markLessonCompleted(lesson.id);
            if (!mounted) return;
            setState(() {});
            final fresh = GamificationService.newlyUnlocked(
              widget.prefs,
              before,
            );
            final badgeNote = fresh.isEmpty
                ? ''
                : ' Badge baru: ${fresh.map((b) => b.title).join(', ')} 🏅';
            _showSnack(
              '${lesson.title} selesai! Progress bertambah 🎉$badgeNote',
            );
          },
          onQuiz: () => _openQuiz(lesson),
          bestQuizScore: widget.prefs.hasQuizScore(lesson.id)
              ? widget.prefs.quizBestScore(lesson.id)
              : null,
        ),
      ),
    );
  }

  void _openQuiz(Lesson lesson) {
    if (lesson.premium && !widget.prefs.isPremium) {
      _showPremium();
      return;
    }
    final quiz = quizForLesson(lesson.id);
    if (quiz == null) {
      _showSnack('Kuis untuk materi ini sedang disiapkan.');
      return;
    }
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          lesson: lesson,
          quiz: quiz,
          prefs: widget.prefs,
          onFinished: () => setState(() {}),
        ),
      ),
    );
  }

  void _openLessonById(String id) {
    for (final lesson in lessons) {
      if (lesson.id == id) {
        _openLesson(lesson);
        return;
      }
    }
  }

  Future<void> _showPremium() async {
    final navigatorContext = _navigatorKey.currentContext;
    if (navigatorContext == null) return;
    await showModalBottomSheet<void>(
      context: navigatorContext,
      isScrollControlled: true,
      backgroundColor: OcinColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: OcinColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: OcinColors.amber.withValues(alpha: 0.14),
                  border: Border.all(
                    color: OcinColors.amber.withValues(alpha: 0.5),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: OcinColors.amber.withValues(alpha: 0.25),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.diamond_outlined,
                  color: OcinColors.amber,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: HudLabel(
                'OCIN PREMIUM · MODE DEMO',
                color: OcinColors.amber,
                fontSize: 9.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Ocin Premium',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 23,
                fontWeight: FontWeight.w600,
                color: OcinColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Belajar tanpa batas, makin dalam, makin seru.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: OcinColors.muted),
            ),
            const SizedBox(height: 20),
            const _Benefit(
              icon: Icons.chat_bubble_outline,
              text: 'Chat Ocin tanpa batas',
            ),
            const _Benefit(
              icon: Icons.lock_open_outlined,
              text: 'Materi lanjutan: lubang hitam, kosmologi, astrofisika',
            ),
            const _Benefit(
              icon: Icons.calculate_outlined,
              text: 'Seluruh rumus Physics & Math',
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: OcinColors.cream,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: OcinColors.amber.withValues(alpha: 0.24),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Paket bulanan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Rp29.000',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: OcinColors.indigo,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Mode demo — tidak ada pembayaran nyata.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: OcinColors.muted),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                await widget.prefs.setPremium(true);
                if (sheetContext.mounted) Navigator.pop(sheetContext);
                if (!mounted) return;
                setState(() {});
                _showSnack('Premium aktif! Selamat belajar 🎉');
              },
              child: const Text('Aktifkan Premium (Demo)'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _resetDemo() async {
    await widget.prefs.resetDemo();
    if (!mounted) return;
    _showSnack('Data demo sudah direset.');
  }

  String get _tabBackground => switch (_tab) {
    1 => 'assets/images/bg_learn.jpg',
    2 => 'assets/images/bg_explore.jpg',
    3 => 'assets/images/bg_account.jpg',
    _ => 'assets/images/cozy_cabin_bg.png',
  };

  List<Color> get _tabScrim => switch (_tab) {
    1 => const [Color(0xA6101A2B), Color(0x8C101A2B), Color(0xB80B1320)],
    2 => const [Color(0x80050C15), Color(0x94081420), Color(0xC2081320)],
    3 => const [Color(0xA6100C0A), Color(0x9418110D), Color(0xC20C0907)],
    _ => const [Color(0x33131923), Color(0x66131923), Color(0x99131923)],
  };

  Widget _buildCurrentTab() {
    return switch (_tab) {
      1 => LessonsScreen(
        prefs: widget.prefs,
        onOpenMenu: _openSidebar,
        onOpenLesson: _openLesson,
        onPremium: _showPremium,
      ),
      2 => ExploreScreen(
        prefs: widget.prefs,
        onOpenMenu: _openSidebar,
        onPremium: _showPremium,
      ),
      3 => ProfileScreen(
        prefs: widget.prefs,
        accounts: widget.accounts,
        onOpenMenu: _openSidebar,
        onPremium: _showPremium,
        onReset: _resetDemo,
        onNameChanged: () => setState(() {}),
        onAccountChanged: _onAccountChanged,
        onOpenSettings: _openSettings,
      ),
      _ => HomeScreen(
        prefs: widget.prefs,
        onOpenMenu: _openSidebar,
        onOpenChat: _openChat,
        onOpenNotifications: _openNotifications,
        onOpenShop: _openShop,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _changes,
      builder: (context, _) => MaterialApp(
        title: 'Ocin — Belajar Astronomi',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _messengerKey,
        theme: OcinTheme.light,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          // Gabungkan pengaturan aplikasi dengan skala teks sistem.
          final systemScale = media.textScaler.scale(1.0);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(
                (systemScale * widget.prefs.textScale).clamp(0.8, 2.0),
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: Scaffold(
          key: _scaffoldKey,
          // Izinkan geser ke kanan dari mana saja di layar untuk membuka sidebar.
          drawerEdgeDragWidth: double.infinity,
          drawer: OcinSidebar(
            prefs: widget.prefs,
            accounts: widget.accounts,
            onChat: _openChat,
            onAchievements: _openAchievements,
            onShop: _openShop,
            onDailyQuest: _openDailyQuest,
            onNotifications: _openNotifications,
            onSettings: _openSettings,
          ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Latar realistis sesuai suasana tiap ruang.
              IgnorePointer(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 520),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    fit: StackFit.expand,
                    children: [...previousChildren, ?currentChild],
                  ),
                  // Latar ikut bergeser halus mengikuti kemiringan perangkat.
                  child: ValueListenableBuilder<Offset>(
                    key: ValueKey('bg-$_tabBackground'),
                    valueListenable: MotionService.instance.tilt,
                    builder: (context, tilt, _) => Transform.translate(
                      offset: Offset(-tilt.dx * 5, tilt.dy * 4),
                      child: Transform.scale(
                        scale: 1.04,
                        child: Image.asset(
                          _tabBackground,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Selubung gelap lembut supaya konten tetap nyaman dibaca.
              IgnorePointer(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: _tabScrim,
                      stops: const [0.0, 0.48, 1.0],
                    ),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                reverseDuration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (currentChild, previousChildren) => Stack(
                  fit: StackFit.expand,
                  children: [...previousChildren, ?currentChild],
                ),
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(
                    begin: const Offset(0.04, 0.02),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey('tab-$_tab'),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 88),
                    child: _buildCurrentTab(),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: CuteBottomNav(
                  currentIndex: _tab,
                  onSelect: (index) {
                    if (index == _tab) return;
                    setState(() => _tab = index);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Benefit({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: OcinColors.amber.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: OcinColors.amber.withValues(alpha: 0.28),
              ),
            ),
            child: Icon(icon, size: 18, color: OcinColors.amber),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.35,
                color: OcinColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

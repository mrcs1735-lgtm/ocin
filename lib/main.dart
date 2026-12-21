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
import 'services/preferences_service.dart';
import 'theme/ocin_theme.dart';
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
          emoji: '🔔',
          subtitle: 'Belum ada notifikasi baru',
          message: 'Nanti notifikasi misi, pengingat belajar, dan kabar astronomi akan muncul di sini.',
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
          emoji: '🛍️',
          subtitle: 'Segera hadir',
          message: 'Di sini nanti kamu bisa menukar bintang untuk item lucu dan membuka kunci spesial.',
        ),
      ),
    );
  }

  void _openDailyQuest() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => const SimpleInfoScreen(
          title: 'Daily Quest',
          emoji: '📅',
          subtitle: 'Misi harian segera hadir',
          message: 'Selesaikan misi harian untuk dapat XP dan bintang tambahan. Fitur ini sedang disiapkan.',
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
            const Center(child: Text('💎', style: TextStyle(fontSize: 42))),
            const SizedBox(height: 8),
            const Text(
              'Ocin Premium',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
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
                borderRadius: BorderRadius.circular(16),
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
          drawer: OcinSidebar(
            prefs: widget.prefs,
            accounts: widget.accounts,
            currentTab: _tab,
            onSelectTab: (index) => setState(() => _tab = index),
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
              Image.asset('assets/images/cozy_cabin_bg.png', fit: BoxFit.cover),
              // Selubung hangat supaya latar galaksi menyatu dengan nuansa cozy.
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x33131923), Color(0x99131923)],
                    ),
                  ),
                ),
              ),
              IndexedStack(
                index: _tab,
                children: [
                  HomeScreen(
                    prefs: widget.prefs,
                    onOpenMenu: _openSidebar,
                    onOpenChat: _openChat,
                  ),
                  LessonsScreen(
                    prefs: widget.prefs,
                    onOpenMenu: _openSidebar,
                    onOpenLesson: _openLesson,
                    onPremium: _showPremium,
                  ),
                  ExploreScreen(
                    prefs: widget.prefs,
                    onOpenMenu: _openSidebar,
                    onPremium: _showPremium,
                  ),
                  ProfileScreen(
                    prefs: widget.prefs,
                    accounts: widget.accounts,
                    onOpenMenu: _openSidebar,
                    onPremium: _showPremium,
                    onReset: _resetDemo,
                    onNameChanged: () => setState(() {}),
                    onAccountChanged: _onAccountChanged,
                    onOpenSettings: _openSettings,
                  ),
                ],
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
              color: OcinColors.mint.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: Color(0xFF2A9D8F)),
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

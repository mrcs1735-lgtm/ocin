import 'package:app_melfa/data/lessons.dart';
import 'package:app_melfa/data/quizzes.dart';
import 'package:app_melfa/models/lesson.dart';
import 'package:app_melfa/main.dart';
import 'package:app_melfa/screens/auth_screen.dart';
import 'package:app_melfa/screens/quiz_screen.dart';
import 'package:app_melfa/screens/settings_screen.dart';
import 'package:app_melfa/services/account_service.dart';
import 'package:app_melfa/services/gamification_service.dart';
import 'package:app_melfa/services/preferences_service.dart';
import 'package:app_melfa/widgets/observatory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> openSidebar(
    WidgetTester tester, {
    String key = 'open-sidebar',
  }) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    final id = switch (label) {
      'Beranda' => 'home',
      'Learn' => 'learn',
      'Eksplore' => 'explore',
      'Account' => 'account',
      _ => label.toLowerCase(),
    };
    await tester.tap(find.byKey(Key('nav-$id')));
    await tester.pumpAndSettle();
  }

  testWidgets('Ocin menampilkan beranda dan bisa berpindah tab', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-mascot')), findsOneWidget);
    expect(find.textContaining('Hai! Aku Ocin'), findsOneWidget);

    await openSidebar(tester);
    expect(find.text('Achievments'), findsOneWidget);
    expect(find.text('Daily Quest'), findsOneWidget);
    expect(find.byKey(const Key('sidebar-Beranda')), findsNothing);
    expect(find.byKey(const Key('sidebar-Learn')), findsNothing);
    expect(find.byKey(const Key('sidebar-Eksplore')), findsNothing);
    expect(find.byKey(const Key('sidebar-Account')), findsNothing);
    await tester.tapAt(const Offset(335, 300));
    await tester.pumpAndSettle();

    await openTab(tester, 'Learn');
    expect(find.text('Astrion'), findsOneWidget);
    expect(find.text('Cosmera'), findsOneWidget);
    expect(find.text('Astrovex'), findsOneWidget);

    await openTab(tester, 'Eksplore');
    expect(find.text('Eksplore'), findsWidgets);
    expect(find.text('Fenomena langit'), findsOneWidget);
  });

  testWidgets('Bottom nav lucu berpindah tab', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-mascot')), findsOneWidget);
    expect(find.byKey(const Key('nav-home')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-learn')));
    await tester.pumpAndSettle();
    expect(find.text('Astrion'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-explore')));
    await tester.pumpAndSettle();
    expect(find.text('Fenomena langit'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-account')));
    await tester.pumpAndSettle();
    expect(find.text('Badge pencapaian'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-home')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-mascot')), findsOneWidget);
  });

  testWidgets('Nama yang disimpan tampil di sidebar', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      PreferencesService.userNameKey: 'Melfa',
    });
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();
    await openSidebar(tester);

    expect(find.text('Melfa'), findsOneWidget);
  });

  testWidgets('Bubble Ocin muncul saat masuk lalu menghilang', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hai! Aku Ocin'), findsOneWidget);

    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hai! Aku Ocin'), findsNothing);
  });

  testWidgets('Pengaturan bisa dibuka dan ukuran teks tersimpan', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    await openTab(tester, 'Account');

    await tester.ensureVisible(find.text('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Ukuran teks'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged!(1.2);
    await tester.pumpAndSettle();

    expect(prefs.textScale, closeTo(1.2, 0.0001));
    expect(find.text('120%'), findsOneWidget);

    final settingsContext = tester.element(find.byType(SettingsScreen));
    expect(
      MediaQuery.textScalerOf(settingsContext).scale(10),
      closeTo(12.0, 0.0001),
    );

    await tester.drag(
      find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(ListView),
      ),
      const Offset(0, -1200),
    );
    await tester.pumpAndSettle();
    expect(find.text('Akses premium (demo)'), findsOneWidget);
    final premiumSwitch = tester.widget<Switch>(find.byType(Switch));
    premiumSwitch.onChanged!(true);
    await tester.pumpAndSettle();

    expect(prefs.isPremium, isTrue);
  });

  test('unlock premium peninjauan hanya berlaku sekali', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    expect(prefs.isPremium, isFalse);

    await prefs.applyReviewUnlockOnce();
    expect(prefs.isPremium, isTrue);

    await prefs.setPremium(false);
    await prefs.applyReviewUnlockOnce();
    expect(prefs.isPremium, isFalse);
  });

  testWidgets('Akun lokal tersinkron dengan sapaan beranda', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();
    final accounts = LocalAccountService(prefs.storage);

    await tester.pumpWidget(OcinApp(prefs: prefs, accounts: accounts));
    await tester.pumpAndSettle();

    await openTab(tester, 'Account');
    await tester.ensureVisible(find.text('Buat akun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat akun'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);

    await tester.enterText(find.byKey(const Key('auth-name')), 'Melfa');
    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'melfa@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('auth-password')),
      'rahasia123',
    );
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();

    expect(accounts.account?.email, 'melfa@example.com');
    expect(accounts.account?.name, 'Melfa');
    expect(prefs.savedUserName, 'Melfa');

    await openTab(tester, 'Beranda');
    expect(find.byKey(const Key('home-mascot')), findsOneWidget);
  });

  test('Kuis menyimpan skor terbaik, XP, streak, dan ikut direset', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    expect(prefs.quizCompletedCount, 0);
    expect(prefs.quizXp, 0);
    expect(prefs.perfectQuizCount, 0);
    expect(prefs.quizBestScore('tata-surya'), 0);

    final xp1 = await prefs.recordQuizResult(
      lessonId: 'tata-surya',
      correct: 2,
      total: 4,
    );
    expect(xp1, 30);
    expect(prefs.quizBestScore('tata-surya'), 50);
    expect(prefs.quizCompletedCount, 1);
    expect(prefs.quizXp, 30);
    expect(prefs.quizStreak, 1);

    final xp2 = await prefs.recordQuizResult(
      lessonId: 'tata-surya',
      correct: 1,
      total: 4,
    );
    expect(xp2, 10);
    expect(prefs.quizBestScore('tata-surya'), 50);
    expect(prefs.quizXp, 40);
    expect(prefs.quizStreak, 1);

    final xp3 = await prefs.recordQuizResult(
      lessonId: 'planet',
      correct: 4,
      total: 4,
    );
    expect(xp3, 70);
    expect(prefs.quizCompletedCount, 2);
    expect(prefs.quizXp, 110);
    expect(prefs.perfectQuizCount, 1);

    await prefs.resetDemo();
    expect(prefs.quizCompletedCount, 0);
    expect(prefs.quizXp, 0);
    expect(prefs.quizStreak, 0);
    expect(prefs.perfectQuizCount, 0);
  });

  test('Gamifikasi memberi badge dan level sesuai progres', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    expect(GamificationService.unlockedIds(prefs), isEmpty);
    expect(GamificationService.levelForXp(prefs.quizXp), 1);
    expect(GamificationService.tierForXp(0).title, 'Bintang Kecil');

    await prefs.markLessonCompleted('tata-surya');
    expect(GamificationService.unlockedIds(prefs), contains('firstLesson'));

    final before = GamificationService.unlockedIds(prefs);
    await prefs.recordQuizResult(lessonId: 'tata-surya', correct: 4, total: 4);
    final fresh = GamificationService.newlyUnlocked(
      prefs,
      before,
    ).map((badge) => badge.id).toList();
    expect(fresh, containsAll(['firstQuiz', 'perfectQuiz']));
    expect(GamificationService.levelForXp(prefs.quizXp), 2);
    expect(GamificationService.xpToNext(prefs.quizXp), 80);
    expect(
      GamificationService.progressToNext(prefs.quizXp),
      closeTo(10 / 90, 0.001),
    );

    await prefs.recordQuizResult(lessonId: 'planet', correct: 4, total: 4);
    expect(GamificationService.unlockedIds(prefs), contains('xp100'));
    expect(GamificationService.levelForXp(prefs.quizXp), 2);

    await prefs.recordQuizResult(lessonId: 'bulan', correct: 4, total: 4);
    expect(GamificationService.levelForXp(prefs.quizXp), 3);
    expect(
      GamificationService.tierForXp(prefs.quizXp).title,
      'Penjelajah Bulan',
    );
  });

  testWidgets('Kuis materi bisa dijawab, menampilkan hasil, dan diulang', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    await openTab(tester, 'Learn');
    await tester.tap(find.text('Astrion'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(lessons.first.title));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('lesson-quiz')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lesson-quiz')));
    await tester.pumpAndSettle();

    expect(find.byType(QuizScreen), findsOneWidget);
    final quiz = quizForLesson(lessons.first.id)!;
    for (final question in quiz.questions) {
      await tester.tap(find.byKey(Key('quiz-option-${question.correctIndex}')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(QuizScreen),
          matching: find.text('Benar! 🎉'),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byKey(const Key('quiz-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('quiz-next')));
      await tester.pumpAndSettle();
    }

    expect(
      find.descendant(
        of: find.byType(QuizScreen),
        matching: find.text('Kuis selesai!'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(QuizScreen), matching: find.text('100%')),
      findsOneWidget,
    );
    expect(prefs.quizBestScore(lessons.first.id), 100);
    expect(prefs.quizXp, greaterThan(0));
    expect(find.byKey(const Key('quiz-new-badges')), findsOneWidget);
    expect(find.byKey(const Key('quiz-level-up')), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz-restart')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(QuizScreen),
        matching: find.text(quiz.questions.first.prompt),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('quiz-next')), findsNothing);
  });

  testWidgets('Profil menampilkan level dan badge pencapaian', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();
    await prefs.markLessonCompleted('tata-surya');
    await prefs.recordQuizResult(lessonId: 'tata-surya', correct: 4, total: 4);

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();
    await openTab(tester, 'Account');

    expect(find.text('LEVEL 2 · Pengintai Langit'), findsOneWidget);
    expect(find.text('Badge pencapaian'), findsOneWidget);
    await tester.ensureVisible(find.text('Langkah Pertama'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah Pertama'), findsOneWidget);
  });

  test('Kurikulum punya 3 level dan tiap materi punya teori', () {
    expect(lessonLevels, ['Astrion', 'Cosmera', 'Astrovex']);
    expect(lessons.length, 31);
    expect(lessons.where((l) => l.level == Level.pemula).length, 10);
    expect(lessons.where((l) => l.level == Level.menengah).length, 11);
    expect(lessons.where((l) => l.level == Level.lanjutan).length, 10);

    for (final lesson in lessons) {
      expect(lesson.categories, isNotEmpty, reason: lesson.id);
      expect(
        lesson.sections.length,
        greaterThanOrEqualTo(3),
        reason: lesson.id,
      );
      expect(lesson.sources, isNotEmpty, reason: lesson.id);
    }
    expect(lessons.first.id, 'astrion-astronomi');
    expect(lessons.first.categories.first, 'Astrion');
  });

  testWidgets('Learn menampilkan materi per level dan membuka halaman teori', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();
    await openTab(tester, 'Learn');

    expect(find.text('Astrion'), findsOneWidget);
    expect(find.text('Cosmera'), findsOneWidget);
    expect(find.text('Astrovex'), findsOneWidget);

    await tester.tap(find.text('Astrion'));
    await tester.pumpAndSettle();

    expect(find.text('Apa Itu Astronomi'), findsOneWidget);
    expect(find.text('Bola Langit dan Konstelasi'), findsOneWidget);

    await tester.tap(find.text('Apa Itu Astronomi'));
    await tester.pumpAndSettle();

    expect(find.text('Apa Itu Astronomi'), findsWidgets);
    expect(find.text('Sumber ilmiah'), findsOneWidget);
    expect(find.byKey(const Key('lesson-quiz')), findsOneWidget);
  });

  testWidgets('Tap Ocin memantul, mengganti sapaan, lalu bubble menyingkir', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hai! Aku Ocin'), findsOneWidget);

    // Sapaan pertama menghilang otomatis setelah 8 detik.
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hai! Aku Ocin'), findsNothing);

    // Tap Ocin memunculkan sapaan berikutnya.
    await tester.tap(find.byKey(const Key('home-mascot-tap')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Eh, kamu balik lagi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-mascot-tap')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Langit malam ini cerah'), findsOneWidget);

    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.textContaining('Langit malam ini cerah'), findsNothing);
  });

  testWidgets('Bubble sapaan Ocin bisa diketuk untuk membuka chat', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ocin-bubble-tap')));
    await tester.pumpAndSettle();

    expect(find.text('Panduan belajar astronomi'), findsOneWidget);
  });

  testWidgets('Pojok kanan atas beranda punya tombol notifikasi dan bintang', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      PreferencesService.starBalanceKey: 12,
    });
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    final notif = find.byKey(const Key('home-notifications'));
    final stars = find.byKey(const Key('home-stars'));
    expect(notif, findsOneWidget);
    expect(stars, findsOneWidget);
    expect(
      find.descendant(of: stars, matching: find.text('12')),
      findsOneWidget,
    );

    // Tombol notifikasi membuka ruang Notifikasi.
    await tester.tap(notif);
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi'), findsWidgets);
    expect(find.text('Belum ada notifikasi baru'), findsOneWidget);
    // Halaman notifikasi memakai latar kabin berjendela tanpa jendela langit kecil.
    expect(find.byType(SkyPortal), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/cozy_cabin_bg.png',
      ),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tombol bintang membuka Shop untuk menukar bintang.
    await tester.tap(find.byKey(const Key('home-stars')));
    await tester.pumpAndSettle();
    expect(find.text('Shop'), findsWidgets);
    expect(find.text('Segera hadir'), findsOneWidget);
  });

  testWidgets('Saldo bintang bisa ditambah dan dipakai di Shop', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();
    expect(prefs.starBalance, 0);

    await prefs.addStars(20);
    expect(prefs.starBalance, 20);
    expect(await prefs.spendStars(15), isTrue);
    expect(prefs.starBalance, 5);
    expect(await prefs.spendStars(10), isFalse);
    expect(prefs.starBalance, 5);
  });

  testWidgets('Geser ke samping di beranda langsung membuka sidebar', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    // Geser ke kanan dari tengah layar (bukan hanya dari tepi kiri).
    await tester.fling(
      find.byKey(const Key('home-mascot')),
      const Offset(260, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(find.text('Achievments'), findsOneWidget);
    expect(find.byKey(const Key('sidebar-Chat Ocin')), findsOneWidget);
  });

  testWidgets('Tap kepala dan perut Ocin memberi reaksi berbeda', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    final rect = tester.getRect(find.byKey(const Key('home-mascot-tap')));
    // Tap kepala: Ocin menutup mata senang dan memantul.
    await tester.tapAt(Offset(rect.center.dx, rect.top + rect.height * 0.32));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const Key('mascot-happy-eyes')), findsOneWidget);
    expect(find.byKey(const ValueKey('mascot-pose-1')), findsOneWidget);

    // Tap perut: Ocin bergoyang lucu.
    await tester.pumpAndSettle();
    await tester.tapAt(Offset(rect.center.dx, rect.top + rect.height * 0.78));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(const ValueKey('mascot-pose-2')), findsOneWidget);
  });

  testWidgets('Tap jendela mengubah fase bulan', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    // Tunggu bubble sapaan menyingkir agar jendela tidak tertutup.
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('moon-phase-0')), findsOneWidget);
    final rect = tester.getRect(find.byKey(const Key('home-window-tap')));
    await tester.tapAt(
      Offset(rect.left + rect.width * 0.28, rect.top + rect.height * 0.24),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('moon-phase-1')), findsOneWidget);

    await tester.tapAt(
      Offset(rect.left + rect.width * 0.28, rect.top + rect.height * 0.24),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('moon-phase-2')), findsOneWidget);
  });

  testWidgets('Stiker jendela menampilkan XP dan streak', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      PreferencesService.quizXpKey: 120,
      PreferencesService.quizStreakKey: 3,
    });
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    final tag = find.byKey(const Key('home-sky-tag'));
    expect(tag, findsOneWidget);
    expect(
      find.descendant(of: tag, matching: find.text('120 XP')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tag, matching: find.text('3 hari')),
      findsOneWidget,
    );
  });
}

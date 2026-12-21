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

  Future<void> openTab(
    WidgetTester tester,
    String label, {
    String menuKey = 'open-sidebar',
  }) async {
    await openSidebar(tester, key: menuKey);
    await tester.tap(find.byKey(Key('sidebar-$label')));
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
    await tester.tap(find.byKey(const Key('sidebar-Learn')));
    await tester.pumpAndSettle();
    expect(find.text('Astrion'), findsOneWidget);
    expect(find.text('Cosmera'), findsOneWidget);
    expect(find.text('Astrovex'), findsOneWidget);

    await openTab(tester, 'Eksplore', menuKey: 'open-sidebar-learn');
    expect(find.text('Eksplore 🚀'), findsOneWidget);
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

    await openTab(tester, 'Beranda', menuKey: 'open-sidebar-account');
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
}

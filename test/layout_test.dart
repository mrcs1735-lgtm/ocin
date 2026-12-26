import 'package:app_melfa/main.dart';
import 'package:app_melfa/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Semua ruang utama aman di layar ponsel 360x800', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      PreferencesService.userNameKey: 'Melfa',
    });
    final prefs = await PreferencesService.load();

    await tester.pumpWidget(OcinApp(prefs: prefs));
    await tester.pumpAndSettle();

    Future<void> openMenu({String key = 'open-sidebar'}) async {
      final finder = find.byKey(Key(key));
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> goTo(String label, {String menuKey = 'open-sidebar'}) async {
      await openMenu(key: menuKey);
      final item = find.byKey(Key('sidebar-$label'));
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    Future<void> scrollTo(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }

    Future<void> scrollToTop() async {
      final list = find.byType(Scrollable).hitTestable().first;
      await tester.drag(list, const Offset(0, 1500));
      await tester.pumpAndSettle();
      final again = find.byType(Scrollable).hitTestable().first;
      await tester.drag(again, const Offset(0, 1500));
      await tester.pumpAndSettle();
    }

    // Beranda.
    expect(find.byKey(const Key('home-mascot')), findsOneWidget);

    // Sidebar: gulir ke bawah untuk memastikan semua item bisa dijangkau.
    await openMenu();
    await tester.ensureVisible(find.byKey(const Key('sidebar-Daily Quest')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('sidebar-Pengaturan')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(335, 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-learn')));
    await tester.pumpAndSettle();

    // Learn.
    expect(find.text('Astrion'), findsOneWidget);
    await scrollTo(find.text('Astrovex'));
    await scrollTo(find.text('Astrion'));
    await tester.tap(find.text('Astrion'));
    await tester.pumpAndSettle();
    expect(find.text('Apa Itu Astronomi'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bola Langit dan Konstelasi'),
      140,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bola Langit dan Konstelasi'));
    await tester.pumpAndSettle();
    expect(find.text('Sumber ilmiah'), findsOneWidget);
    await scrollTo(find.byKey(const Key('lesson-quiz')));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Eksplore.
    await tester.tap(find.byKey(const Key('nav-explore')));
    await tester.pumpAndSettle();
    expect(find.text('Physics & Math'), findsOneWidget);
    await tester.tap(find.text('Physics & Math'));
    await tester.pumpAndSettle();
    expect(find.text('Rumus di balik fenomena alam semesta'), findsOneWidget);
    await tester.tap(find.text('Hukum Gravitasi Newton'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Arti variabel'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Fenomena langit'),
      140,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Sumber: NASA — Eclipses'),
      180,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await scrollToTop();

    // Account.
    await tester.tap(find.byKey(const Key('nav-account')));
    await tester.pumpAndSettle();
    expect(find.text('Badge pencapaian'), findsOneWidget);
    await scrollTo(find.text('Sumber & kredit'));
    await scrollTo(find.text('Badge pencapaian'));
    await scrollToTop();

    // Achievements.
    await goTo('Achievments', menuKey: 'open-sidebar-account');
    expect(find.text('KOLEKSI STIKER MISI'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Semua Materi'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await scrollToTop();

    // Ruang-ruang fitur.
    for (final entry in {
      'Daily Quest': 'open-sidebar-account',
      'Shop': 'open-sidebar-account',
      'Notifikasi': 'open-sidebar-account',
    }.entries) {
      await goTo(entry.key, menuKey: entry.value);
      expect(find.byType(CustomPaint), findsWidgets);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}

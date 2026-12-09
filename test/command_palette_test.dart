import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/pdf/cv_pdf.dart';
import 'package:flutter_cv/state/app_state.dart';
import 'package:flutter_cv/ui/app.dart';
import 'package:flutter_cv/ui/command_palette.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeCvPlatform platform;

  setUp(() {
    platform = installFakePlatform();
  });

  Future<AppState> openPalette(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(CvApp(state: state));
    await tester.pumpAndSettle();

    final ctx = state.navigatorKey.currentContext!;
    // Deliberately not awaited; it completes when the palette is dismissed.
    showCommandPalette(ctx, state);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    return state;
  }

  Finder inDialog(Finder matching) => find.descendant(of: find.byType(Dialog), matching: matching);

  Future<void> filter(WidgetTester tester, String query) async {
    await tester.enterText(inDialog(find.byType(TextField)), query);
    await tester.pumpAndSettle();
  }

  Future<void> activate(WidgetTester tester, String query, String matchText) async {
    await filter(tester, query);
    final match = inDialog(find.text(matchText));
    expect(match, findsWidgets, reason: 'query "$query" -> "$matchText"');
    await tester.ensureVisible(match.first);
    await tester.pumpAndSettle();
    await tester.tap(match.first);
    await tester.pumpAndSettle();
  }

  testWidgets('tab destinations', (tester) async {
    var state = await openPalette(tester);
    await activate(tester, 'home', 'Portfolio');
    expect(state.route, 'home');

    state = await openPalette(tester);
    await activate(tester, 'go to work tab', 'Work');
    expect(state.route, 'work');

    state = await openPalette(tester);
    await activate(tester, 'go to skills tab', 'Skills');
    expect(state.route, 'skills');

    state = await openPalette(tester);
    await activate(tester, 'go to contact tab', 'Contact');
    expect(state.route, 'contact');
  });

  testWidgets('pushed pages', (tester) async {
    var state = await openPalette(tester);
    await activate(tester, 'profile', 'About me');
    expect(state.route, 'about');

    state = await openPalette(tester);
    await activate(tester, 'work history', 'Experience');
    expect(state.route, 'experience');

    state = await openPalette(tester);
    await activate(tester, 'degree', 'Education & Certifications');
    expect(state.route, 'education');
  });

  testWidgets('projects (with/without Play badge accent), case studies', (tester) async {
    final withPlay = Cv.projects.firstWhere((p) => p.badge('play') != null);
    var state = await openPalette(tester);
    await activate(tester, withPlay.id, withPlay.name);
    expect(state.route, withPlay.id);

    final withoutPlay = Cv.projects.firstWhere((p) => p.badge('play') == null);
    state = await openPalette(tester);
    await activate(tester, withoutPlay.id, withoutPlay.name);
    expect(state.route, withoutPlay.id);
  });

  testWidgets('Save as PDF', (tester) async {
    await openPalette(tester);
    await activate(tester, 'cv resume print export', 'Save as PDF');
    expect(platform.downloads, hasLength(1));
    expect(platform.downloads.single.filename, CvPdf.filename);
  });

  testWidgets('GitHub profile', (tester) async {
    await openPalette(tester);
    await activate(tester, 'repos source', 'GitHub profile');
    expect(platform.openedUrls, [Cv.github]);
  });

  testWidgets('Email me', (tester) async {
    await openPalette(tester);
    await activate(tester, 'say hello hire contact mail', 'Email me');
    expect(platform.mailOrTelUrls.single, startsWith('mailto:${Cv.email}?subject='));
  });

  testWidgets('theme toggle and theme colour', (tester) async {
    final state = await openPalette(tester);
    expect(state.mode, ThemeMode.system);

    await tester.enterText(inDialog(find.byType(TextField)), 'theme dark light system');
    await tester.pumpAndSettle();
    final match = inDialog(find.text('Switch to dark mode'));
    await tester.tap(match.first);
    await tester.pumpAndSettle();
    expect(state.mode, ThemeMode.dark);
    expect(platform.storage[AppState.themeKey], 'dark');
  });

  testWidgets('HTML version of this CV', (tester) async {
    await openPalette(tester);
    await activate(tester, 'website web', 'HTML version of this CV');
    expect(platform.openedUrls, [Cv.htmlCv]);
  });
}

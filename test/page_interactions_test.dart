import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/state/app_state.dart';
import 'package:flutter_cv/ui/app.dart';
import 'package:flutter_cv/ui/pushed_pages.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeCvPlatform platform;

  setUp(() {
    platform = installFakePlatform();
  });

  Future<AppState> pumpCvRoute(WidgetTester tester, String route, {Widget Function(AppState)? page}) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    if (page != null) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: page(state))));
    } else {
      await tester.pumpWidget(CvApp(state: state));
      await tester.pumpAndSettle();
      state.go(route);
    }
    await tester.pumpAndSettle();
    return state;
  }

  Finder widgetWithText(Type type, String text) => find.widgetWithText(type, text);

  Future<void> resetRoute(WidgetTester tester, AppState state, String route) async {
    state.go(route);
    await tester.pumpAndSettle();
  }

  Future<void> invokeFilled(WidgetTester tester, String label) async {
    final f = widgetWithText(FilledButton, label);
    expect(f, findsWidgets, reason: label);
    tester.widgetList<FilledButton>(f).first.onPressed!.call();
    await tester.pumpAndSettle();
  }

  Future<void> invokeOutlined(WidgetTester tester, String label) async {
    final f = widgetWithText(OutlinedButton, label);
    expect(f, findsWidgets, reason: label);
    tester.widgetList<OutlinedButton>(f).first.onPressed!.call();
    await tester.pumpAndSettle();
  }

  Future<void> invokeTextButton(WidgetTester tester, String label) async {
    final f = widgetWithText(TextButton, label);
    expect(f, findsWidgets, reason: label);
    tester.widgetList<TextButton>(f).first.onPressed!.call();
    await tester.pumpAndSettle();
  }

  // ------------------------------------------------------------------ Home
  testWidgets('HomePage interactive buttons', (tester) async {
    final state = await pumpCvRoute(tester, 'home');

    await invokeFilled(tester, 'Contact me'); // bottom
    await resetRoute(tester, state, 'home');
    await invokeFilled(tester, 'Hire me'); // hero
    await resetRoute(tester, state, 'home');

    // Invoke *every* Save-as-PDF button on the page.
    final saves = widgetWithText(OutlinedButton, 'Save as PDF');
    expect(saves, findsWidgets);
    for (final button in tester.widgetList<OutlinedButton>(saves).toList()) {
      button.onPressed!.call();
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  // ---------------------------------------------------------------- Skills
  testWidgets('SkillsPage hire-me button', (tester) async {
    await pumpCvRoute(tester, 'skills');
    await invokeFilled(tester, 'Put these skills to work — hire me');
  });

  // ------------------------------------------------------------------ Work
  testWidgets('WorkPage experience apps, education tiles', (tester) async {
    await pumpCvRoute(tester, 'work');

    // First experience app chip (Elme / Aura / Salaty shipped during NTG Clarity).
    final shippedProjectId = Cv.experience.first.apps.first;
    final shippedProject = Cv.projectById(shippedProjectId)!;
    final appChip = find.widgetWithText(ActionChip, shippedProject.name);
    expect(appChip, findsWidgets);
    tester.widgetList<ActionChip>(appChip).first.onPressed!.call();
    await tester.pumpAndSettle();

    // Reset route to work.
    // (State.go pushed a project page; we just verify no exception.)
  });

  testWidgets('WorkPage education + certification tiles', (tester) async {
    await pumpCvRoute(tester, 'work');

    final degree = find.widgetWithText(ListTile, Cv.degreeTitle);
    expect(degree, findsOneWidget);
    tester.widget<ListTile>(degree).onTap!.call();
    await tester.pumpAndSettle();
  });

  testWidgets('WorkPage certification tiles open education', (tester) async {
    await pumpCvRoute(tester, 'work');

    final firstCert = Cv.certs.first.title;
    // Two certifications at most are shown on Work.
    final certTiles = find.widgetWithText(ListTile, firstCert);
    expect(certTiles, findsOneWidget);
    tester.widget<ListTile>(certTiles).onTap!.call();
    await tester.pumpAndSettle();
  });

  // --------------------------------------------------------------- Contact
  testWidgets('ContactPage buttons and tiles', (tester) async {
    await pumpCvRoute(tester, 'contact');

    await invokeFilled(tester, 'Say hello');
    expect(platform.mailOrTelUrls.last, startsWith('mailto:${Cv.email}'));

    // GitHub
    final github = find.widgetWithText(ListTile, 'GitHub');
    tester.widget<ListTile>(github).onTap!.call();
    await tester.pumpAndSettle();
    expect(platform.openedUrls, contains(Cv.github));

    // Email tile + copy
    final email = find.widgetWithText(ListTile, 'Email');
    tester.widget<ListTile>(email).onTap!.call();
    await tester.pumpAndSettle();
    expect(platform.mailOrTelUrls.last, startsWith('mailto:${Cv.email}'));

    final emailCopy = find.descendant(of: email, matching: find.byType(IconButton));
    expect(emailCopy, findsOneWidget);
    tester.widget<IconButton>(emailCopy).onPressed!.call();
    await tester.pumpAndSettle();
    expect(platform.copiedTexts, contains(Cv.email));

    // Phone tile + copy
    final phone = find.widgetWithText(ListTile, 'Phone');
    tester.widget<ListTile>(phone).onTap!.call();
    await tester.pumpAndSettle();
    expect(platform.mailOrTelUrls.last, 'tel:${Cv.phoneRaw}');

    final phoneCopy = find.descendant(of: phone, matching: find.byType(IconButton));
    tester.widget<IconButton>(phoneCopy).onPressed!.call();
    await tester.pumpAndSettle();
    expect(platform.copiedTexts, contains(Cv.phone));

    // AI Fluency certificate
    final cert = find.widgetWithText(ListTile, 'AI Fluency certificate');
    tester.widget<ListTile>(cert).onTap!.call();
    await tester.pumpAndSettle();
    expect(platform.openedUrls, contains(Cv.badgeVerify));

    // HTML version
    final html = find.widgetWithText(ListTile, 'HTML version of this CV');
    tester.widget<ListTile>(html).onTap!.call();
    await tester.pumpAndSettle();
    expect(platform.openedUrls, contains(Cv.htmlCv));

    // Save as PDF
    await invokeFilled(tester, 'Save as PDF');
  });

  testWidgets('ContactPage embedded preview notice', (tester) async {
    platform.embedded = true;
    await pumpCvRoute(tester, 'contact');
    expect(
      find.text('Downloads are blocked inside previews — open the site in its own tab to save the file.'),
      findsOneWidget,
    );
  });

  // -------------------------------------------------------- Experience page
  testWidgets('ExperiencePage links and app chips', (tester) async {
    await pumpCvRoute(tester, 'experience');

    // Bullet with an inline link (freelance Omar-user--market).
    final bullet = Cv.experience.expand((e) => e.bullets).firstWhere((b) => b.linkUrl != null);
    final linkLabel = bullet.linkLabel ?? '';
    final link = find.widgetWithText(InkWell, linkLabel);
    expect(link, findsWidgets);
    tester.widgetList<InkWell>(link).first.onTap!.call();
    await tester.pumpAndSettle();
    expect(platform.openedUrls, contains(bullet.linkUrl!));

    // "Shipped during this role" app chips.
    final shippedId = Cv.experience.first.apps.first;
    final shippedName = Cv.projectById(shippedId)!.name;
    final appChip = find.widgetWithText(ActionChip, shippedName);
    expect(appChip, findsWidgets);
    tester.widgetList<ActionChip>(appChip).first.onPressed!.call();
    await tester.pumpAndSettle();
  });

  // -------------------------------------------------------- Education page
  testWidgets('EducationPage PDF button + certifications', (tester) async {
    await pumpCvRoute(tester, 'education');
    await invokeFilled(tester, 'Save the full résumé as PDF');

    // Certifications with URLs open externally; without URLs are inert.
    for (final cert in Cv.certs) {
      final tile = find.widgetWithText(ListTile, cert.title);
      expect(tile, findsOneWidget, reason: cert.title);
      final onTap = tester.widget<ListTile>(tile).onTap;
      if (cert.url == null) {
        expect(onTap, isNull);
      } else {
        onTap!.call();
        await tester.pumpAndSettle();
        expect(platform.openedUrls, contains(cert.url!));
      }
    }
  });

  // ---------------------------------------------------------- Project page
  testWidgets('ProjectPage all action buttons (Elme: metric, award, Play, PDF, back)', (tester) async {
    final project = Cv.projectById('elme')!;
    final state = await pumpCvRoute(tester, project.id);
    expect(state, isNotNull);

    // Project name, kicker, metric, result, award...
    expect(find.text(project.name), findsWidgets);
    expect(find.text(project.metric!), findsOneWidget);
    expect(find.text(project.metricLabel!), findsOneWidget);
    expect(find.text(project.resultNote!), findsOneWidget);
    expect(find.text(project.award!), findsOneWidget);

    await invokeFilled(tester, 'View on Google Play');
    expect(platform.openedUrls, contains(project.badge('play')!.url!));

    await invokeOutlined(tester, 'Save as PDF');
    await invokeTextButton(tester, 'All projects');
  });

  testWidgets('ProjectPage repo button (Market: GitHub only); no Play hidden', (tester) async {
    final project = Cv.projectById('market')!;
    await pumpCvRoute(tester, project.id);

    expect(find.widgetWithText(FilledButton, 'View on Google Play'), findsNothing);
    await invokeFilled(tester, 'View on GitHub'); // FilledButton.tonalIcon is a FilledButton
    expect(platform.openedUrls, contains(project.badge('github')!.url!));
  });

  testWidgets('ProjectPage synthetic project with Play + GitHub + no metric', (tester) async {
    const synthetic = CvProject(
      id: 'x',
      name: 'X',
      kicker: 'k',
      client: 'c',
      tag: 't',
      one: 'o',
      highlights: [],
      problem: 'p',
      approach: 'a',
      stack: [],
      hue: 0,
      badges: [CvBadge(kind: 'play', url: 'https://play'), CvBadge(kind: 'github', url: 'https://github')],
    );
    await pumpCvRoute(tester, 'x', page: (state) => ProjectPage(state: state, project: synthetic));
    expect(find.text('X'), findsWidgets);
    expect(find.textContaining('internal users'), findsNothing);

    await invokeFilled(tester, 'View on Google Play');
    await invokeFilled(tester, 'View on GitHub');
  });
}

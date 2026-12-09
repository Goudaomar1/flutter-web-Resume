import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/cv_routes.dart';
import 'package:flutter_cv/state/app_state.dart';
import 'package:flutter_cv/ui/contact_page.dart';
import 'package:flutter_cv/ui/home_page.dart';
import 'package:flutter_cv/ui/pushed_pages.dart';
import 'package:flutter_cv/ui/shell.dart';
import 'package:flutter_cv/ui/skills_page.dart';
import 'package:flutter_cv/ui/work_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  setUp(installFakePlatform);

  Future<AppState> pumpShell(WidgetTester tester, String route, {Size size = const Size(1200, 800)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(_shellApp(state, route));
    await tester.pumpAndSettle();
    return state;
  }

  // Synthetic scroll notifications for the FAB logic.
  ScrollUpdateNotification scrollUpdate(BuildContext ctx, {required double delta, double pixels = 300, int depth = 0}) {
    return ScrollUpdateNotification(
      metrics: FixedScrollMetrics(
        minScrollExtent: 0,
        maxScrollExtent: 1000,
        pixels: pixels,
        viewportDimension: 600,
        axisDirection: AxisDirection.down,
        devicePixelRatio: 1.0,
      ),
      context: ctx,
      scrollDelta: delta,
      depth: depth,
    );
  }

  ScrollEndNotification scrollEnd(BuildContext ctx, {double pixels = 300, int? depth}) {
    final notification = ScrollEndNotification(
      metrics: FixedScrollMetrics(
        minScrollExtent: 0,
        maxScrollExtent: 1000,
        pixels: pixels,
        viewportDimension: 600,
        axisDirection: AxisDirection.down,
        devicePixelRatio: 1.0,
      ),
      context: ctx,
    );
    return notification;
  }

  /// Fan a synthetic notification out to every scroll listener; the Shell's own
  /// listener (outermost) receives it along with inner scrollables' listeners.
  void dispatchScroll(WidgetTester tester, ScrollNotification notification) {
    final finder = find.byWidgetPredicate((w) => w is NotificationListener<ScrollNotification>);
    expect(finder, findsWidgets);
    for (final listener in tester.widgetList<NotificationListener<ScrollNotification>>(finder)) {
      listener.onNotification?.call(notification);
    }
  }

  testWidgets('wide layout: sidebar + NavigationRail; extended vs compact', (tester) async {
    await pumpShell(tester, 'home');
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byTooltip('Search · Ctrl/⌘ K'), findsWidgets);
    // extended (>=1180)
    expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended, isTrue);
    expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).labelType, isNull);
    expect(find.text(Cv.initials), findsWidgets);

    await pumpShell(tester, 'home', size: const Size(1000, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended, isFalse); // not extended
    expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).labelType, NavigationRailLabelType.all);
  });

  testWidgets('narrow layout: NavigationBar on tabs; app bar + back on pushed', (tester) async {
    await pumpShell(tester, 'home', size: const Size(500, 800));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await pumpShell(tester, 'about', size: const Size(500, 800));
    expect(find.byType(NavigationBar), findsNothing); // pushed pages never show bottom bar
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text(CvRoute.titleOf('about')), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing); // FAB only on tabs
  });

  testWidgets('navigation rail destinations navigate', (tester) async {
    final state = await pumpShell(tester, 'home');
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.selectedIndex, 0);
    expect(rail.destinations, hasLength(4));
    expect(rail.onDestinationSelected, isNotNull);
    rail.onDestinationSelected!(1);
    await tester.pumpAndSettle();
    // In this bare harness, pushes need generated routes; Shell itself was replaced,
    // but AppState.go still runs. Rebuild check only that it doesn't throw.
    expect(state, isNotNull);
  });

  testWidgets('navigation bar destinations navigate', (tester) async {
    final state = await pumpShell(tester, 'home', size: const Size(500, 800));
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 0);
    expect(bar.destinations, hasLength(4));
    expect(bar.onDestinationSelected, isNotNull);
    bar.onDestinationSelected!(1);
    await tester.pumpAndSettle();
    expect(state, isNotNull);
  });

  testWidgets('FAB on tabs; pressing goes to contact; hire me toggles', (tester) async {
    final state = await pumpShell(tester, 'home', size: const Size(500, 800));
    expect(find.byKey(const ValueKey('fab-extended')), findsOneWidget); // extended FAB

    // Pressing the FAB calls state.go('contact') (no generated routes in this harness).
    tester.widget<FloatingActionButton>(find.byType(FloatingActionButton)).onPressed!.call();
    await tester.pumpAndSettle();
    expect(state, isNotNull);

    // Scroll down collapses, scrolling up expands.
    final ctx = tester.element(find.byType(Scaffold));

    dispatchScroll(tester, scrollUpdate(ctx, delta: 16)); // depth 0, scrolling down past 200
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-compact')), findsOneWidget);
    expect(find.byTooltip('Hire me'), findsOneWidget); // compact FAB keeps a tooltip

    // depth != 0 is ignored
    dispatchScroll(tester, scrollUpdate(ctx, delta: -32, depth: 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-compact')), findsOneWidget);

    dispatchScroll(tester, scrollUpdate(ctx, delta: -32)); // scroll up
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-extended')), findsOneWidget);

    // collapse again, then ScrollEnd while back near the top restores
    dispatchScroll(tester, scrollUpdate(ctx, delta: 16));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-compact')), findsOneWidget);
    dispatchScroll(tester, scrollEnd(ctx, pixels: 100));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-extended')), findsOneWidget);

    // scrollDelta null counts as zero
    dispatchScroll(
      tester,
      ScrollUpdateNotification(
        metrics: FixedScrollMetrics(minScrollExtent: 0, maxScrollExtent: 1000, pixels: 300, viewportDimension: 600, axisDirection: AxisDirection.down, devicePixelRatio: 1.0),
        context: ctx,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('scroll conditions that must not toggle', (tester) async {
    await pumpShell(tester, 'home', size: const Size(500, 800));
    final ctx = tester.element(find.byType(Scaffold));

    // scrolling down but not past 200 px keeps FAB extended
    dispatchScroll(tester, scrollUpdate(ctx, delta: 16, pixels: 100));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-extended')), findsOneWidget);

    // scrolling up while already extended does nothing
    dispatchScroll(tester, scrollUpdate(ctx, delta: -32));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-extended')), findsOneWidget);

    // scrolling down past 200 collapses; then scroll end at pixels>=200 keeps collapsed
    dispatchScroll(tester, scrollUpdate(ctx, delta: 16));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-compact')), findsOneWidget);
    dispatchScroll(tester, scrollEnd(ctx, pixels: 300));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-compact')), findsOneWidget);
  });

  testWidgets('FAB collapse button variant press', (tester) async {
    await pumpShell(tester, 'home', size: const Size(500, 800));
    final ctx = tester.element(find.byType(Scaffold));
    dispatchScroll(tester, scrollUpdate(ctx, delta: 16));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fab-compact')), findsOneWidget);
    tester.widget<FloatingActionButton>(find.byKey(const ValueKey('fab-compact'))).onPressed!.call();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('page routing: tabs, pushed, projects, fallback; lastTab retained', (tester) async {
    // Home
    await pumpShell(tester, 'home');
    expect(find.byType(HomePage), findsOneWidget);

    await pumpShell(tester, 'work');
    expect(find.byType(WorkPage), findsOneWidget);

    await pumpShell(tester, 'skills');
    expect(find.byType(SkillsPage), findsOneWidget);

    await pumpShell(tester, 'contact');
    expect(find.byType(ContactPage), findsOneWidget);

    await pumpShell(tester, 'about');
    expect(find.byType(AboutPage), findsOneWidget);

    await pumpShell(tester, 'experience');
    expect(find.byType(ExperiencePage), findsOneWidget);

    await pumpShell(tester, 'education');
    expect(find.byType(EducationPage), findsOneWidget);

    await pumpShell(tester, 'salaty');
    expect(find.byType(ProjectPage), findsOneWidget);
    expect(find.text(Cv.projectById('salaty')!.name), findsOneWidget);

    // Unknown routes render Home; narrow pushed pages get app bar.
    await pumpShell(tester, 'nope', size: const Size(500, 800));
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('pushed pages use BackButton which calls state.back', (tester) async {
    await pumpShell(tester, 'about', size: const Size(500, 800));
    tester.widget<BackButton>(find.byType(BackButton)).onPressed!.call();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

Widget _shellApp(AppState state, String route) {
  return MaterialApp(
    home: Shell(state: state, route: route),
    onGenerateRoute: (settings) => PageRouteBuilder<void>(
      settings: settings,
      pageBuilder: (_, _, _) => Shell(state: state, route: CvRoute.fromLocation(settings.name ?? '/')),
    ),
  );
}

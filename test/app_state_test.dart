import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/cv_routes.dart';
import 'package:flutter_cv/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeCvPlatform platform;

  setUp(() {
    platform = installFakePlatform();
  });

  testWidgets('constructor reads persisted preferences', (tester) async {
    expect(AppState().mode, ThemeMode.system);
    expect(AppState().seed, AppState.defaultSeed);

    // _parseMode variants
    for (final (raw, mode) in [
      ('light', ThemeMode.light),
      ('dark', ThemeMode.dark),
      ('system', ThemeMode.system),
      ('nonsense', ThemeMode.system),
    ]) {
      platform.storage[AppState.themeKey] = raw;
      expect(AppState().mode, mode, reason: raw);
    }
    platform.storage.remove(AppState.themeKey);
  });

  testWidgets('constructor reads persisted seed colours', (tester) async {
    // _parseSeed variants
    platform.storage[AppState.seedKey] = '#0A84FF';
    expect(AppState().seed.toARGB32(), 0xFF0A84FF);

    platform.storage[AppState.seedKey] = '#ff2d55';
    expect(AppState().seed.toARGB32(), 0xFFFF2D55);

    platform.storage[AppState.seedKey] = '#FFF'; // too short
    expect(AppState().seed, AppState.defaultSeed);

    platform.storage[AppState.seedKey] = 'FF2D55'; // no leading #
    expect(AppState().seed, AppState.defaultSeed);

    platform.storage[AppState.seedKey] = '#FF2D5x'; // invalid hex
    expect(AppState().seed, AppState.defaultSeed);

    platform.storage[AppState.seedKey] = '#FF2D5544'; // too long
    expect(AppState().seed, AppState.defaultSeed);

    platform.storage.remove(AppState.seedKey); // null
    expect(AppState().seed, AppState.defaultSeed);
  });

  testWidgets('constructor reads the initial route', (tester) async {
    final dispatcher = tester.platformDispatcher;

    dispatcher.defaultRouteNameTestValue = '/';
    var state = AppState();
    expect(state.route, 'home');
    expect(state.lastTab, 'home');

    dispatcher.defaultRouteNameTestValue = '#work';
    state = AppState();
    expect(state.route, 'work');
    expect(state.lastTab, 'work');

    dispatcher.defaultRouteNameTestValue = '#salaty';
    state = AppState();
    expect(state.route, 'salaty');
    expect(state.lastTab, 'home');

    dispatcher.defaultRouteNameTestValue = '#nope';
    state = AppState();
    expect(state.route, 'home');
    expect(state.lastTab, 'home');

    dispatcher.defaultRouteNameTestValue = '/';
  });

  test('go returns safely when no navigator is attached; unknown routes go home', () {
    final state = AppState();
    state.go('nope'); // normalised to home, but no Navigator yet
    state.go('work'); // no Navigator yet
    expect(state.route, 'home');
  });

  testWidgets('go routes tabs, pushed pages and projects; back pops and falls back', (tester) async {
    final state = AppState();
    await tester.pumpWidget(_testApp(state, observer: CvRouteObserver(state)));
    await tester.pumpAndSettle();
    expect(state.route, 'home');

    // Tabs replace.
    state.go('work');
    await tester.pumpAndSettle();
    expect(state.route, 'work');

    state.go('nope'); // unknown -> home
    await tester.pumpAndSettle();
    expect(state.route, 'home');

    // Pushed pages push.
    state.go('about');
    await tester.pumpAndSettle();
    expect(state.route, 'about');

    // Projects push; project -> project replaces.
    state.go('elme');
    await tester.pumpAndSettle();
    expect(state.route, 'elme');

    state.go('salaty');
    await tester.pumpAndSettle();
    expect(state.route, 'salaty');
    expect(CvRoute.titleOf(state.route), contains('Salaty'));

    // Back pops; project -> project had replaced Elme, so About is below.
    state.back();
    await tester.pumpAndSettle();
    expect(state.route, 'about');

    state.back();
    await tester.pumpAndSettle();

    // Back when nothing to pop: fall back to home.
    while (state.navigatorKey.currentState!.canPop()) {
      state.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
    }
    state.back();
    await tester.pumpAndSettle();
    expect(state.route, 'home');
  });

  test('back returns safely when no navigator is attached', () {
    AppState().back();
  });

  testWidgets('navigation observer tracks push, pop, replace, remove', (tester) async {
    final state = AppState();
    final observer = CvRouteObserver(state);
    await tester.pumpWidget(_testApp(state, observer: observer));
    await tester.pumpAndSettle();

    observer.didPush(_named('work'), null);
    expect(state.route, 'work');
    expect(state.lastTab, 'work');

    observer.didPush(_named('work'), null); // unchanged route short-circuits
    expect(state.route, 'work');

    observer.didPush(_named('about'), null); // pushed page does not move lastTab
    expect(state.route, 'about');
    expect(state.lastTab, 'work');

    observer.didPop(_named('about'), _named('work'));
    expect(state.route, 'work');

    observer.didReplace(newRoute: _named('skills'), oldRoute: _named('work'));
    expect(state.route, 'skills');

    observer.didRemove(_named('skills'), _named('home'));
    expect(state.route, 'home');

    observer.didPush(_namedWithoutName(), null); // null name ignored
    expect(state.route, 'home');

    observer.didReplace(); // null new route ignored
    expect(state.route, 'home');
  });

  testWidgets('isDark reflects mode and system brightness; toggleTheme flips', (tester) async {
    final state = AppState();
    late BuildContext ctx;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(platformBrightness: Brightness.dark),
        child: Builder(builder: (context) { ctx = context; return const SizedBox(); }),
      ),
    );

    expect(state.mode, ThemeMode.system);
    expect(state.isDark(ctx), isTrue); // system + dark platform

    state.setMode(ThemeMode.light);
    expect(state.isDark(ctx), isFalse);
    expect(platform.storage[AppState.themeKey], 'light');

    state.toggleTheme(ctx); // light -> dark
    expect(state.mode, ThemeMode.dark);
    expect(state.isDark(ctx), isTrue);
    expect(platform.storage[AppState.themeKey], 'dark');

    state.toggleTheme(ctx); // dark -> light
    expect(state.mode, ThemeMode.light);

    state.setMode(ThemeMode.system);
    expect(state.isDark(ctx), isTrue);
  });

  testWidgets('isDark: system + light platform is light', (tester) async {
    final state = AppState();
    late BuildContext ctx;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(platformBrightness: Brightness.light),
        child: Builder(builder: (context) { ctx = context; return const SizedBox(); }),
      ),
    );
    expect(state.isDark(ctx), isFalse);
  });

  test('setSeed persists hex; seedHex formats colour; requestPalette notifies', () {
    final state = AppState();
    var notifications = 0;
    state.addListener(() => notifications++);

    expect(state.seedHex, '#0A84FF');

    state.setSeed(const Color(0xFFFF2D55));
    expect(state.seed.toARGB32(), 0xFFFF2D55);
    expect(state.seedHex, '#FF2D55');
    expect(platform.storage[AppState.seedKey], '#FF2D55');
    expect(notifications, 1);

    state.setSeed(const Color(0xFF00C7BE));
    expect(state.seedHex, '#00C7BE');

    state.requestPalette();
    expect(state.paletteRequests, 1);
    state.requestPalette();
    expect(state.paletteRequests, 2);
    expect(notifications, 4);
  });

  test('statics: keys, seeds and seed names match', () {
    expect(AppState.themeKey, isNotEmpty);
    expect(AppState.seedKey, isNotEmpty);
    expect(AppState.seeds, hasLength(AppState.seedNames.length));
    expect(AppState.seeds, contains(AppState.defaultSeed));
  });
}

Widget _testApp(AppState state, {NavigatorObserver? observer}) {
  return MaterialApp(
    navigatorKey: state.navigatorKey,
    navigatorObservers: [?observer],
    initialRoute: 'home',
    onGenerateRoute: (settings) {
      final name = CvRoute.fromLocation(settings.name ?? '/');
      return PageRouteBuilder<void>(
        settings: RouteSettings(name: name),
        pageBuilder: (_, _, _) => Scaffold(body: Text('page $name')),
      );
    },
  );
}

Route<dynamic> _named(String name) => PageRouteBuilder<void>(
      settings: RouteSettings(name: name),
      pageBuilder: (_, _, _) => const SizedBox(),
    );

Route<dynamic> _namedWithoutName() => PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => const SizedBox(),
    );

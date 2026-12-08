import 'package:material_ui/material_ui.dart';

import '../cv_routes.dart';
import '../platform/cv_platform.dart';

/// App-wide state: current route, light/dark/system, theme seed colour, and
/// a counter the shell watches to open the command palette (Ctrl/⌘+K is bound
/// on the DOM, outside Flutter's focus system).
///
/// Routing uses Flutter's own [Navigator] (keys in [navigatorKey]) so the
/// browser URL — `#work`, `#salaty`, … — and the back/forward buttons are
/// handled by the framework's hash URL strategy.
class AppState extends ChangeNotifier {
  AppState() {
    final p = CvPlatform.instance;
    _mode = _parseMode(p.localGet(themeKey));
    _seed = _parseSeed(p.localGet(seedKey)) ?? defaultSeed;
    _route = CvRoute.fromLocation(
      WidgetsBinding.instance.platformDispatcher.defaultRouteName,
    );
    if (!CvRoute.isKnown(_route)) _route = 'home';
    _lastTab = CvRoute.isTab(_route) ? _route : 'home';
  }

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static const themeKey = 'cv_theme';
  static const seedKey = 'cv_seed';
  static const defaultSeed = Color(0xFF0A84FF);

  /// Same eight presets as the HTML version, in the same order.
  static const seeds = <Color>[
    Color(0xFF0A84FF),
    Color(0xFF7C4DFF),
    Color(0xFFFF453A),
    Color(0xFFFF9F0A),
    Color(0xFF34C759),
    Color(0xFFFF2D55),
    Color(0xFF00C7BE),
    Color(0xFFBF5AF2),
  ];

  static const seedNames = [
    'Blue',
    'Purple',
    'Red',
    'Orange',
    'Green',
    'Pink',
    'Teal',
    'Violet',
  ];

  ThemeMode _mode = ThemeMode.system;
  Color _seed = defaultSeed;
  String _route = 'home';
  String _lastTab = 'home';
  int _paletteRequests = 0;

  ThemeMode get mode => _mode;
  Color get seed => _seed;
  String get route => _route;
  String get lastTab => _lastTab;
  int get paletteRequests => _paletteRequests;

  static ThemeMode _parseMode(String? raw) => switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  static Color? _parseSeed(String? raw) {
    if (raw == null || !raw.startsWith('#') || raw.length != 7) return null;
    final v = int.tryParse(raw.substring(1), radix: 16);
    return v == null ? null : Color(0xFF000000 | v);
  }

  /// Navigate: tabs replace the current page, everything else is pushed so
  /// the back arrow (and the browser's back button) returns to where you were.
  void go(String route) {
    if (!CvRoute.isKnown(route)) route = 'home';
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    if (CvRoute.isTab(route)) {
      nav.pushReplacementNamed(route);
    } else if (CvRoute.isProject(_route) && CvRoute.isProject(route)) {
      nav.pushReplacementNamed(route);
    } else {
      nav.pushNamed(route);
    }
  }

  /// Back arrow on pushed pages.
  void back() {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed('home');
    }
  }

  /// Called by [_RouteObserver] as the Navigator changes pages.
  void _routeChanged(String route) {
    if (route == _route) return;
    _route = route;
    if (CvRoute.isTab(route)) _lastTab = route;
    notifyListeners();
  }

  bool isDark(BuildContext context) =>
      _mode == ThemeMode.dark ||
      (_mode == ThemeMode.system &&
          MediaQuery.platformBrightnessOf(context) == Brightness.dark);

  void toggleTheme(BuildContext context) {
    setMode(isDark(context) ? ThemeMode.light : ThemeMode.dark);
  }

  void setMode(ThemeMode mode) {
    _mode = mode;
    CvPlatform.instance.localSet(themeKey, mode.name);
    notifyListeners();
  }

  void setSeed(Color seed) {
    _seed = seed;
    CvPlatform.instance.localSet(seedKey, seedHex);
    notifyListeners();
  }

  /// `#RRGGBB` of the current seed (stored in localStorage, passed to the PDF).
  String get seedHex =>
      '#${_seed.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  /// Opens the command palette from anywhere (top-bar button or Ctrl/⌘+K).
  void requestPalette() {
    _paletteRequests++;
    notifyListeners();
  }
}

/// Keeps [AppState.route] in sync with the Navigator (push, pop, replace).
class CvRouteObserver extends NavigatorObserver {
  CvRouteObserver(this._state);

  final AppState _state;

  void _update(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null) _state._routeChanged(CvRoute.fromLocation(name));
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _update(route);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _update(previousRoute);
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _update(newRoute);
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _update(previousRoute);
}

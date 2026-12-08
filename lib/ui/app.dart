import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../cv_routes.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'command_palette.dart';
import 'shell.dart';

/// Root widget. Routes are plain names — `home`, `work`, `about`, `salaty`, … —
/// which Flutter's hash URL strategy shows as `#work`, `#about`, `#salaty`, so
/// the same deep links as the HTML CV work here too.
class CvApp extends StatefulWidget {
  const CvApp({super.key, required this.state});

  final AppState state;

  @override
  State<CvApp> createState() => _CvAppState();
}

class _CvAppState extends State<CvApp> {
  late int _seenPaletteRequest;

  @override
  void initState() {
    super.initState();
    _seenPaletteRequest = widget.state.paletteRequests;
    widget.state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    super.dispose();
  }

  /// Ctrl/⌘+K and the top-bar search button both bump [AppState.paletteRequests];
  /// one listener here opens exactly one palette, however many pages are stacked.
  void _onStateChanged() {
    if (widget.state.paletteRequests == _seenPaletteRequest) return;
    _seenPaletteRequest = widget.state.paletteRequests;
    final ctx = widget.state.navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) showCommandPalette(ctx, widget.state);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'Omar Gouda · Flutter Developer',
        // Flutter's Title widget writes document.title on every rebuild, so
        // the per-route title must come from here.
        onGenerateTitle: (_) => '${CvRoute.titleOf(state.route)} · ${Cv.shortName}',
        debugShowCheckedModeBanner: false,
        navigatorKey: state.navigatorKey,
        navigatorObservers: [CvRouteObserver(state)],
        // A deep link like #salaty becomes "/" + "/salaty", so the back
        // arrow and the browser's back button lead to the home page.
        initialRoute: _initialRoute(),
        onGenerateRoute: _onGenerateRoute,
        theme: buildTheme(state.seed, Brightness.light),
        darkTheme: buildTheme(state.seed, Brightness.dark),
        themeMode: state.mode,
      ),
    );
  }

  String _initialRoute() {
    final initial = CvRoute.fromLocation(
      WidgetsBinding.instance.platformDispatcher.defaultRouteName,
    );
    return initial == 'home' ? '/' : '/$initial';
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final route = CvRoute.fromLocation(settings.name ?? '/');
    return PageRouteBuilder<void>(
      settings: RouteSettings(name: route),
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, _, _) => Shell(state: widget.state, route: route),
      transitionsBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

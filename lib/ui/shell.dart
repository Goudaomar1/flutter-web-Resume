import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../cv_routes.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'contact_page.dart';
import 'home_page.dart';
import 'pushed_pages.dart';
import 'skills_page.dart';
import 'work_page.dart';

const _navItems = <({String id, String label, IconData icon, IconData selected})>[
  (id: 'home', label: 'Home', icon: Icons.home_outlined, selected: Icons.home_rounded),
  (id: 'work', label: 'Work', icon: Icons.work_outline_rounded, selected: Icons.work_rounded),
  (id: 'skills', label: 'Skills', icon: Icons.handyman_outlined, selected: Icons.handyman_rounded),
  (id: 'contact', label: 'Contact', icon: Icons.chat_bubble_outline_rounded, selected: Icons.chat_bubble_rounded),
];

/// Hosts one route: a tab page with bottom bar + FAB, or a pushed page
/// (About / Experience / Education / case study) with a back arrow. On wide
/// screens the bottom bar becomes a navigation rail.
class Shell extends StatefulWidget {
  const Shell({super.key, required this.state, required this.route});

  final AppState state;
  final String route;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  bool _fabExtended = true;

  /// Collapse the "Hire me" FAB to its icon while scrolling down, restore it
  /// when scrolling back up — same behaviour as the HTML version.
  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is ScrollUpdateNotification) {
      final delta = n.scrollDelta ?? 0;
      if (delta > 8 && n.metrics.pixels > 200 && _fabExtended) {
        setState(() => _fabExtended = false);
      } else if (delta < -8 && !_fabExtended) {
        setState(() => _fabExtended = true);
      }
    } else if (n is ScrollEndNotification && n.metrics.pixels < 200 && !_fabExtended) {
      setState(() => _fabExtended = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 860;
        final extendedRail = constraints.maxWidth >= 1180;
        return ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) {
            final state = widget.state;
            final route = widget.route;
            final isTab = CvRoute.isTab(route);
            final tabIndex = CvRoute.tabs.indexOf(isTab ? route : state.lastTab).clamp(0, _navItems.length - 1);

            final content = NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: _pageFor(route),
            );

            final fab = AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: FadeTransition(opacity: anim, child: child)),
              child: _fabExtended
                  ? FloatingActionButton.extended(
                      key: const ValueKey('fab-extended'),
                      onPressed: () => state.go('contact'),
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Hire me'),
                    )
                  : FloatingActionButton(
                      key: const ValueKey('fab-compact'),
                      tooltip: 'Hire me',
                      onPressed: () => state.go('contact'),
                      child: const Icon(Icons.send_rounded, size: 22),
                    ),
            );

            return Scaffold(
              appBar: isTab
                  ? null
                  : AppBar(
                      leading: BackButton(onPressed: state.back),
                      title: Text(CvRoute.titleOf(route)),
                    ),
              bottomNavigationBar: wide || !isTab
                  ? null
                  : NavigationBar(
                      selectedIndex: tabIndex,
                      onDestinationSelected: (i) => state.go(_navItems[i].id),
                      destinations: [
                        for (final n in _navItems)
                          NavigationDestination(icon: Icon(n.icon), selectedIcon: Icon(n.selected), label: n.label),
                      ],
                    ),
              floatingActionButton: isTab ? fab : null,
              body: wide
                  ? Row(
                      children: [
                        SafeArea(
                          child: _Sidebar(
                            state: state,
                            tabIndex: tabIndex,
                            extended: extendedRail,
                          ),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          child: SafeArea(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 940),
                                child: content,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : SafeArea(child: content),
            );
          },
        );
      },
    );
  }

  Widget _pageFor(String route) => switch (route) {
        'work' => WorkPage(state: widget.state),
        'skills' => SkillsPage(state: widget.state),
        'contact' => ContactPage(state: widget.state),
        'about' => AboutPage(state: widget.state),
        'experience' => ExperiencePage(state: widget.state),
        'education' => EducationPage(state: widget.state),
        _ => CvRoute.isProject(route)
            ? ProjectPage(state: widget.state, project: Cv.projectById(route)!)
            : HomePage(state: widget.state),
      };
}

/// Wide-screen sidebar: identity block + navigation rail.
class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.state, required this.tabIndex, required this.extended});

  final AppState state;
  final int tabIndex;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final seed = state.seed;
    return Column(
      crossAxisAlignment: extended ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(extended ? 24 : 16, 22, 12, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(gradient: accentGradient(seed), borderRadius: BorderRadius.circular(15)),
                alignment: Alignment.center,
                child: Text(Cv.initials, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Colors.white)),
              ),
              if (extended) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(Cv.shortName, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      Text(Cv.title, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        // NavigationRail lays out a Flexible child, so it must receive a
        // bounded height. A Column gives non-flex children unbounded height;
        // Expanded hands it the space left between the header and the search
        // button (which also replaces the old Spacer).
        Expanded(
          child: NavigationRail(
            extended: extended,
            labelType: extended ? null : NavigationRailLabelType.all,
            selectedIndex: tabIndex,
            onDestinationSelected: (i) => state.go(_navItems[i].id),
            destinations: [
              for (final n in _navItems)
                NavigationRailDestination(icon: Icon(n.icon), selectedIcon: Icon(n.selected), label: Text(n.label)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: IconButton(
            tooltip: 'Search · Ctrl/⌘ K',
            onPressed: state.requestPalette,
            icon: const Icon(Icons.search_rounded),
          ),
        ),
      ],
    );
  }
}

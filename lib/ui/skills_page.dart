import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../state/app_state.dart';
import 'pdf_actions.dart';
import 'widgets.dart';

class SkillsPage extends StatelessWidget {
  const SkillsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        TabHeader(title: 'Skills', subtitle: 'The stack I ship with', actions: headerActions(context, state)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'By what it is used for', subtitle: '${Cv.skills.length} groups · ${Cv.skills.fold<int>(0, (n, g) => n + g.items.length)} tools'),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList.builder(
            itemCount: Cv.skills.length,
            itemBuilder: (context, i) {
              final g = Cv.skills[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(g.icon, color: scheme.onPrimaryContainer, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.group,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    g.blurb,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(spacing: 8, runSpacing: 8, children: [for (final s in g.items) PillChip(s)]),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(child: SectionHeader(title: 'Top skills', subtitle: 'The short version for a quick scan')),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Wrap(spacing: 8, runSpacing: 8, children: [for (final s in Cv.topSkills) PillChip(s)]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(child: SectionHeader(title: 'How I work', subtitle: 'Habits behind every feature')),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: CheckList(Cv.philosophy),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(
            child: FilledButton.icon(
              onPressed: () => state.go('contact'),
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Put these skills to work — hire me'),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

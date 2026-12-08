import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'pdf_actions.dart';
import 'widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final featured = Cv.playProjects;

    return CustomScrollView(
      slivers: [
        TabHeader(
          title: 'Portfolio',
          subtitle: Cv.shortName,
          actions: headerActions(context, state),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(child: _Hero(state: state)),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < Cv.stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: StatTile(value: Cv.stats[i].value, label: Cv.stats[i].label)),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'How I work', subtitle: 'Four habits behind every feature I ship'),
          ),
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
          padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'Featured work', subtitle: 'Apps I shipped to Google Play', moreLabel: 'All projects', onMore: () => state.go('work')),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList.builder(
            itemCount: featured.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProjectCard(project: featured[i], onTap: () => state.go(featured[i].id)),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'Top skills', subtitle: 'What reaches production with me'),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final s in Cv.topSkills) PillChip(s)],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Have a project in mind?', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                    const SizedBox(height: 6),
                    Text(
                      Cv.availability,
                      style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () => state.go('contact'),
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text('Contact me'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => saveCvAsPdf(context, state),
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: const Text('Save as PDF'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Built with Flutter · ${Cv.years} years of production experience · ${Cv.location}',
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final seed = state.seed;
    final onWhite = seed.computeLuminance() > 0.55 ? Colors.black87 : Colors.white;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        gradient: accentGradient(seed),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: seed.withValues(alpha: 0.3), blurRadius: 30, offset: const Offset(0, 16)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(17),
                ),
                alignment: Alignment.center,
                child: Text(
                  Cv.initials,
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: onWhite),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${Cv.title} · ${Cv.platform}',
                      style: text.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: onWhite),
                    ),
                    Text(
                      Cv.location,
                      style: text.bodySmall?.copyWith(color: onWhite.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.verified_rounded, color: onWhite.withValues(alpha: 0.85)),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            Cv.name,
            style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1.2, color: onWhite, height: 1.02),
          ),
          const SizedBox(height: 10),
          Text(
            Cv.tagline,
            style: text.bodyLarge?.copyWith(color: onWhite.withValues(alpha: 0.92), height: 1.4),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final h in Cv.profileHighlights)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    h,
                    style: text.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: onWhite),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () => state.go('contact'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: seed,
                ),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Hire me'),
              ),
              OutlinedButton.icon(
                onPressed: () => saveCvAsPdf(context, state),
                style: OutlinedButton.styleFrom(
                  foregroundColor: onWhite,
                  side: BorderSide(color: onWhite.withValues(alpha: 0.55)),
                ),
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Save as PDF'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

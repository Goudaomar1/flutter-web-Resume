import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'pdf_actions.dart';
import 'widgets.dart';

class WorkPage extends StatelessWidget {
  const WorkPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return CustomScrollView(
      slivers: [
        TabHeader(title: 'Work', subtitle: 'Apps · Experience · Education', actions: headerActions(context, state)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'Projects', subtitle: '${Cv.playProjects.length} on Google Play · ${Cv.webProjects.length} on GitHub'),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList.builder(
            itemCount: Cv.projects.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProjectCard(project: Cv.projects[i], onTap: () => state.go(Cv.projects[i].id)),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'Experience', subtitle: "Where I've worked", moreLabel: 'Full experience', onMore: () => state.go('experience')),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                child: Column(
                  children: [
                    for (var i = 0; i < Cv.experience.length; i++)
                      TimelineEntry(
                        first: i == 0,
                        last: i == Cv.experience.length - 1,
                        title: '${Cv.experience[i].role} — ${Cv.experience[i].company}',
                        subtitle: Cv.experience[i].location,
                        period: Cv.experience[i].period,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (Cv.experience[i].summary != null)
                              Text(
                                Cv.experience[i].summary!,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                              ),
                            if (Cv.experience[i].apps.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final id in Cv.experience[i].apps)
                                    if (Cv.projectById(id) case final p?)
                                      ActionChip(
                                        avatar: Icon(Icons.phone_android_rounded, size: 16, color: projectColor(p.hue)),
                                        label: Text(p.name),
                                        onPressed: () => state.go(p.id),
                                      ),
                                ],
                              ),
                            ],
                          ],
                        ),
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
            child: SectionHeader(title: 'Education & Certifications', subtitle: 'Never stop learning', onMore: () => state.go('education')),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.school_outlined),
                    title: Text(Cv.degreeTitle),
                    subtitle: Text(Cv.degreeOrg),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => state.go('education'),
                  ),
                  for (final c in Cv.certs.take(2))
                    ListTile(
                      leading: const Icon(Icons.workspace_premium_outlined),
                      title: Text(c.title),
                      subtitle: Text(c.org),
                      onTap: () => state.go('education'),
                    ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'About me', subtitle: 'The person behind the apps', moreLabel: 'Read more', onMore: () => state.go('about')),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(Cv.profile, style: text.bodyMedium?.copyWith(height: 1.45)),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

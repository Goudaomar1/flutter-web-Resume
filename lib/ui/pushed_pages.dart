import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'pdf_actions.dart';
import 'widgets.dart';

/// Shared wrapper for pages pushed from a tab (About, Experience, Education,
/// case studies): a list with page padding, capped to a readable width.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: children,
        ),
      ),
    );
  }
}

Widget gap([double h = 14]) => SizedBox(height: h);

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

// ------------------------------------------------------------------ About

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return PageBody(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(Cv.profile, style: text.bodyLarge?.copyWith(height: 1.55)),
          ),
        ),
        gap(16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            PillChip('${Cv.years}+ years'),
            for (final h in Cv.profileHighlights) PillChip(h),
            PillChip(Cv.location, icon: Icons.location_on_outlined),
          ],
        ),
        gap(26),
        _Section(
          title: 'How I work',
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: CheckList(Cv.philosophy),
            ),
          ),
        ),
        gap(26),
        _Section(
          title: 'Top skills',
          child: Wrap(spacing: 8, runSpacing: 8, children: [for (final s in Cv.topSkills) PillChip(s)]),
        ),
        gap(26),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Looking for a Flutter developer?', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(Cv.availability, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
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
                      onPressed: () => openExternal(context, url: Cv.github, title: 'GitHub'),
                      icon: const Icon(Icons.code_rounded, size: 18),
                      label: const Text('GitHub'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------- Experience

class ExperiencePage extends StatelessWidget {
  const ExperiencePage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return PageBody(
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
                  Text(Cv.experience[i].summary!, style: text.bodyMedium?.copyWith(height: 1.45)),
                gap(12),
                for (final b in Cv.experience[i].bullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Container(width: 6, height: 6, decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(b.text, style: text.bodyMedium?.copyWith(height: 1.45)),
                              if (b.linkUrl != null)
                                InkWell(
                                  onTap: () => openExternal(context, url: b.linkUrl!, title: b.linkLabel),
                                  child: Text(
                                    b.linkLabel ?? '',
                                    style: text.bodyMedium?.copyWith(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w700,
                                      decoration: TextDecoration.underline,
                                      decorationColor: scheme.primary.withValues(alpha: 0.5),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (Cv.experience[i].apps.isNotEmpty) ...[
                  gap(4),
                  Text('Shipped during this role', style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                  gap(10),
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
        gap(26),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Every feature ships with tests', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  'Automated tests, code review by seniors and tech leads, and Android release builds — part of the daily loop at NTG Clarity.',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- Education

class EducationPage extends StatelessWidget {
  const EducationPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return PageBody(
      children: [
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.school_outlined, color: scheme.onPrimaryContainer, size: 22),
            ),
            title: Text(Cv.degreeTitle, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${Cv.degreeOrg}\n${Cv.degreeNote}', style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4)),
            ),
          ),
        ),
        gap(26),
        SectionHeader(title: 'Certifications', subtitle: '${Cv.certs.length} courses and certificates'),
        gap(12),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < Cv.certs.length; i++) ...[
                if (i > 0) const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.workspace_premium_outlined),
                  title: Text(Cv.certs[i].title),
                  subtitle: Text(Cv.certs[i].org),
                  trailing: Cv.certs[i].url == null ? null : const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: Cv.certs[i].url == null ? null : () => openExternal(context, url: Cv.certs[i].url!, title: Cv.certs[i].cta ?? 'Open'),
                ),
              ],
            ],
          ),
        ),
        gap(20),
        Text(
          'Background: law, then code — contracts, negotiation and clear writing are part of the toolkit.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        gap(26),
        FilledButton.icon(
          onPressed: () => saveCvAsPdf(context, state),
          icon: const Icon(Icons.download_rounded, size: 18),
          label: const Text('Save the full résumé as PDF'),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Case study

class ProjectPage extends StatelessWidget {
  const ProjectPage({super.key, required this.state, required this.project});

  final AppState state;
  final CvProject project;

  @override
  Widget build(BuildContext context) {
    final p = project;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final play = p.badge('play');
    final repo = p.badge('github');

    return PageBody(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: projectGradient(p.hue),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: projectColor(p.hue).withValues(alpha: 0.3), blurRadius: 28, offset: const Offset(0, 14))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.kicker, style: text.labelLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(p.name, style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1.2)),
              const SizedBox(height: 10),
              Text(p.client, style: text.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.88), height: 1.35)),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white.withValues(alpha: 0.3))),
                    child: Text(p.tag, style: text.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (p.metric != null) ...[
          gap(14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.metric!, style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w900, color: scheme.primary, letterSpacing: -1.5)),
                  Text(p.metricLabel ?? '', style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                  if (p.resultNote != null) ...[
                    const SizedBox(height: 8),
                    Text(p.resultNote!, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.35)),
                  ],
                ],
              ),
            ),
          ),
        ],
        gap(20),
        _Section(
          title: 'What I built',
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: CheckList(p.highlights),
            ),
          ),
        ),
        gap(24),
        _Section(
          title: 'The problem',
          child: Card(
            child: Padding(padding: const EdgeInsets.all(18), child: Text(p.problem, style: text.bodyMedium?.copyWith(height: 1.5))),
          ),
        ),
        gap(24),
        _Section(
          title: 'How I approached it',
          child: Card(
            child: Padding(padding: const EdgeInsets.all(18), child: Text(p.approach, style: text.bodyMedium?.copyWith(height: 1.5))),
          ),
        ),
        if (p.award != null) ...[
          gap(24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [scheme.primaryContainer, scheme.secondaryContainer]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.workspace_premium_rounded, color: scheme.onPrimaryContainer, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Certificate of Thanks', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(p.award!, style: text.bodyMedium?.copyWith(color: scheme.onPrimaryContainer, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        gap(24),
        _Section(
          title: 'Stack',
          child: Wrap(spacing: 8, runSpacing: 8, children: [for (final s in p.stack) PillChip(s)]),
        ),
        gap(26),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (play?.url != null)
              FilledButton.icon(
                onPressed: () => openExternal(context, url: play!.url!, title: 'Google Play'),
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('View on Google Play'),
              ),
            if (repo?.url != null)
              FilledButton.tonalIcon(
                onPressed: () => openExternal(context, url: repo!.url!, title: 'GitHub'),
                icon: const Icon(Icons.code_rounded, size: 18),
                label: const Text('View on GitHub'),
              ),
            OutlinedButton.icon(
              onPressed: () => saveCvAsPdf(context, state),
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Save as PDF'),
            ),
          ],
        ),
        gap(16),
        TextButton.icon(
          onPressed: () => state.go('work'),
          iconAlignment: IconAlignment.start,
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: const Text('All projects'),
        ),
      ],
    );
  }
}

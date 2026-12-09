import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../platform/cv_platform.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'pdf_actions.dart';
import 'widgets.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final seed = state.seed;
    final embedded = CvPlatform.instance.isEmbedded;

    return CustomScrollView(
      slivers: [
        TabHeader(title: 'Contact', subtitle: "Let's build something", actions: headerActions(context, state)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: accentGradient(seed),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: seed.withValues(alpha: 0.3), blurRadius: 30, offset: const Offset(0, 16))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        child: Text(Cv.initials, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Colors.white)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Cv.name, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
                            Text('${Cv.title} · ${Cv.years} years', style: text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Have a Flutter project in mind?',
                    style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.8, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    Cv.availability,
                    style: text.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.92), height: 1.4),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => emailMe(context),
                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: seed),
                        icon: const Icon(Icons.mail_rounded, size: 18),
                        label: const Text('Say hello'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Column(
                children: [
                  InfoTile(
                    icon: Icons.code_rounded,
                    title: 'GitHub',
                    subtitle: 'github.com/Goudaomar1',
                    onTap: () => openExternal(context, url: Cv.github, title: 'GitHub'),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  InfoTile(
                    icon: Icons.mail_outline_rounded,
                    title: 'Email',
                    subtitle: Cv.email,
                    onTap: () => emailMe(context),
                    onCopy: () => copyToClipboard(context, Cv.email),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  InfoTile(
                    icon: Icons.call_outlined,
                    title: 'Phone',
                    subtitle: Cv.phone,
                    onTap: () => callMe(context),
                    onCopy: () => copyToClipboard(context, Cv.phone),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  InfoTile(
                    icon: Icons.verified_outlined,
                    title: 'AI Fluency certificate',
                    subtitle: 'Anthropic · Claude Academy — verify badge',
                    onTap: () => openExternal(context, url: Cv.badgeVerify, title: 'Verify badge'),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  InfoTile(
                    icon: Icons.language_rounded,
                    title: 'HTML version of this CV',
                    subtitle: 'goudaomar1.github.io/HTML-mobile-style-Resume/',
                    onTap: () => openExternal(context, url: Cv.htmlCv, title: 'HTML CV'),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Résumé', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Two A4 pages, generated from this app — experience, every app case study, skills and education.',
                      style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                    ),
                    if (embedded) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Downloads are blocked inside previews — open the site in its own tab to save the file.',
                        style: text.bodySmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => saveCvAsPdf(context, state),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text('Save as PDF'),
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
            child: Center(
              child: Text(
                'Made with Flutter · ${Cv.shortName} · ${Cv.location}',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../platform/cv_platform.dart';
import '../theme.dart';

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Opens an https URL in a new tab. Inside a sandboxed iframe (in-app
/// previews) the browser blocks popups, so the link is shown with a copy
/// button instead — the same fallback the HTML CV uses.
Future<void> openExternal(
  BuildContext context, {
  required String url,
  String? title,
}) async {
  final p = CvPlatform.instance;
  if (!p.isEmbedded) {
    p.openUrl(url);
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => _LinkSheet(url: url, title: title),
  );
}

/// `mailto:` / `tel:` — blocked in sandboxed previews, so copy instead.
Future<void> openMailOrTel(
  BuildContext context, {
  required String url,
  required String value,
  required String title,
}) async {
  final p = CvPlatform.instance;
  if (!p.isEmbedded) {
    p.openMailOrTel(url);
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => _LinkSheet(url: value, title: title, hint: 'Copy it to reach out'),
  );
}

Future<void> copyToClipboard(BuildContext context, String text, {String? done}) async {
  final ok = await CvPlatform.instance.copyText(text);
  if (!context.mounted) return;
  showSnack(context, ok ? (done ?? 'Copied to clipboard') : 'Could not copy — please select the text manually');
}

class _LinkSheet extends StatelessWidget {
  const _LinkSheet({required this.url, this.title, this.hint});

  final String url;
  final String? title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title ?? 'Open link', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              hint ??
                  'Previews can\'t open new tabs. Open the site in its own tab and links work normally.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SelectableText(
                url,
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: scheme.onSurface),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      copyToClipboard(context, url, done: 'Copied');
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Section title ——————— See all →"
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.moreLabel, this.onMore, this.subtitle});

  final String title;
  final String? subtitle;
  final String? moreLabel;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ],
          ),
        ),
        if (onMore != null)
          TextButton.icon(
            onPressed: onMore,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: Text(moreLabel ?? 'See all'),
          ),
      ],
    );
  }
}

class PillChip extends StatelessWidget {
  const PillChip(this.label, {super.key, this.icon, this.onTap});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return Chip(avatar: icon == null ? null : Icon(icon, size: 16), label: Text(label));
    }
    return ActionChip(
      avatar: icon == null ? null : Icon(icon, size: 16),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.2,
                    color: scheme.primary,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Store / repository badge. Badges without a URL (e.g. the App Store) are
/// plain chips; the rest open in a new tab.
class BadgeChip extends StatelessWidget {
  const BadgeChip({super.key, required this.badge});

  final CvBadge badge;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (badge.kind) {
      'play' => (Icons.play_arrow_rounded, 'Google Play'),
      'ios' => (Icons.apple, 'App Store'),
      _ => (Icons.code_rounded, 'GitHub'),
    };
    final url = badge.url;
    return PillChip(
      label,
      icon: icon,
      onTap: url == null ? null : () => openExternal(context, url: url, title: label),
    );
  }
}

/// App card: tinted header with name, kicker and headline metric; one-liner,
/// tags and store badges underneath.
class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, required this.onTap});

  final CvProject project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = project;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
              decoration: BoxDecoration(gradient: projectGradient(p.hue)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(p.kicker, style: text.labelLarge?.copyWith(color: Colors.white.withValues(alpha: 0.92), fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(
                          p.client,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.8), height: 1.25),
                        ),
                      ],
                    ),
                  ),
                  if (p.metric != null) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.26),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.metric!,
                            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.8),
                          ),
                          Text(
                            p.metricLabel ?? '',
                            style: text.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.one, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final b in p.badges) BadgeChip(badge: b),
                      PillChip(p.tag),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.onCopy,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onCopy;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: scheme.onPrimaryContainer, size: 21),
      ),
      title: Text(title),
      subtitle: Text(subtitle, overflow: TextOverflow.ellipsis),
      trailing: trailing ??
          (onCopy == null
              ? const Icon(Icons.chevron_right_rounded)
              : IconButton(
                  tooltip: 'Copy',
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded, size: 19),
                )),
      onTap: onTap,
    );
  }
}

/// Vertical timeline entry for experience / education.
class TimelineEntry extends StatelessWidget {
  const TimelineEntry({
    super.key,
    required this.title,
    required this.subtitle,
    this.period,
    this.child,
    this.first = false,
    this.last = false,
  });

  final String title;
  final String subtitle;
  final String? period;
  final Widget? child;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                // Dot aligned with the entry title, line running down through the entry.
                const SizedBox(height: 6),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.primaryContainer, width: 3),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: last ? Colors.transparent : scheme.outlineVariant.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: first ? 2 : 14, bottom: last ? 2 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  if (period != null)
                    Text(period!, style: text.labelSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700)),
                  if (child != null) ...[const SizedBox(height: 10), child!],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bullet list with check icons (philosophy, highlights).
class CheckList extends StatelessWidget {
  const CheckList(this.items, {super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.check_circle_rounded, size: 18, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Scroll-away header used by the four tab pages.
class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, required this.subtitle, required this.actions});

  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SliverAppBar(
      floating: true,
      snap: true,
      pinned: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 16,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.8),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      actions: actions,
    );
  }
}

/// Standard page padding for sliver lists.
const SliverPadding sliverPad = SliverPadding(padding: EdgeInsets.only(left: 16, top: 8, right: 16));

import 'package:material_ui/material_ui.dart';
import 'dart:math' show max;

import 'package:flutter/services.dart';

import '../cv_data.dart';
import '../cv_routes.dart';
import '../theme.dart';
import '../state/app_state.dart';
import 'pdf_actions.dart';
import 'theme_sheet.dart';
import 'widgets.dart';

class _PaletteItem {
  const _PaletteItem({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.keywords = '',
    this.accent,
  });

  final IconData icon;
  final String label;
  final String hint;
  final String keywords;
  final Color? accent;
  final void Function(BuildContext context) onTap;

  bool matches(String query) =>
      query.isEmpty || '$label $hint $keywords'.toLowerCase().contains(query);
}

/// Ctrl/⌘+K command palette: jump to any section or project, save the PDF,
/// switch theme — all from the keyboard.
Future<void> showCommandPalette(BuildContext context, AppState state) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _PaletteDialog(state: state),
  );
}

class _PaletteDialog extends StatefulWidget {
  const _PaletteDialog({required this.state});

  final AppState state;

  @override
  State<_PaletteDialog> createState() => _PaletteDialogState();
}

class _PaletteDialogState extends State<_PaletteDialog> {
  String _query = '';
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final dark = widget.state.isDark(context);

    void go(String route) => widget.state.go(route);

    final items = <_PaletteItem>[
      for (final id in CvRoute.tabs)
        _PaletteItem(
          icon: switch (id) {
            'home' => Icons.home_rounded,
            'work' => Icons.work_rounded,
            'skills' => Icons.handyman_rounded,
            _ => Icons.chat_bubble_rounded,
          },
          label: CvRoute.tabTitles[id]!,
          hint: CvRoute.tabSubtitles[id]!,
          keywords: 'go to $id tab',
          onTap: (_) => go(id),
        ),
      _PaletteItem(
        icon: Icons.person_rounded,
        label: 'About me',
        hint: 'The person behind the apps',
        keywords: 'profile',
        onTap: (_) => go('about'),
      ),
      _PaletteItem(
        icon: Icons.timeline_rounded,
        label: 'Experience',
        hint: "Where I've worked",
        keywords: 'work history ntg freelance',
        onTap: (_) => go('experience'),
      ),
      _PaletteItem(
        icon: Icons.school_rounded,
        label: 'Education & Certifications',
        hint: 'Never stop learning',
        keywords: 'degree cs50 ai fluency icdl',
        onTap: (_) => go('education'),
      ),
      for (final p in Cv.projects)
        _PaletteItem(
          icon: p.badge('play') != null ? Icons.phone_android_rounded : Icons.code_rounded,
          label: p.name,
          hint: p.kicker,
          keywords: 'project case study ${p.id} ${p.tag}',
          accent: projectColor(p.hue),
          onTap: (_) => go(p.id),
        ),
      _PaletteItem(
        icon: Icons.download_rounded,
        label: 'Save as PDF',
        hint: 'Download the 2-page résumé',
        keywords: 'cv resume print export',
        onTap: (ctx) => saveCvAsPdf(ctx, widget.state),
      ),
      _PaletteItem(
        icon: Icons.code_rounded,
        label: 'GitHub profile',
        hint: 'github.com/Goudaomar1',
        keywords: 'repos source',
        onTap: (ctx) => openExternal(ctx, url: Cv.github, title: 'GitHub'),
      ),
      _PaletteItem(
        icon: Icons.mail_outline_rounded,
        label: 'Email me',
        hint: Cv.email,
        keywords: 'say hello hire contact mail',
        onTap: emailMe,
      ),
      _PaletteItem(
        icon: dark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
        label: dark ? 'Switch to light mode' : 'Switch to dark mode',
        hint: 'Appearance',
        keywords: 'theme dark light system',
        onTap: (ctx) => widget.state.toggleTheme(ctx),
      ),
      _PaletteItem(
        icon: Icons.palette_outlined,
        label: 'Theme colour…',
        hint: 'Re-tone the app',
        keywords: 'seed accent color',
        onTap: (ctx) => showThemeSheet(ctx, widget.state),
      ),
      _PaletteItem(
        icon: Icons.language_rounded,
        label: 'HTML version of this CV',
        hint: 'goudaomar1.github.io/HTML-mobile-style-Resume/',
        keywords: 'website web',
        onTap: (ctx) => openExternal(ctx, url: Cv.htmlCv, title: 'HTML CV'),
      ),
    ];

    final filtered = items.where((i) => i.matches(_query)).toList();
    if (_selected >= filtered.length) _selected = filtered.isEmpty ? 0 : filtered.length - 1;

    void activate(int index) {
      if (index < 0 || index >= filtered.length) return;
      Navigator.of(context).pop();
      filtered[index].onTap(context);
    }

    final screen = MediaQuery.sizeOf(context).width;
    final side = (screen - 640) / 2;
    return Dialog(
      insetPadding: EdgeInsets.fromLTRB(max(16, side), 64, max(16, side), 64),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
      clipBehavior: Clip.antiAlias,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowDown): () => setState(() => _selected = (_selected + 1) % filtered.length),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => setState(() => _selected = (_selected - 1 + filtered.length) % filtered.length),
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 8),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      onChanged: (v) => setState(() {
                        _query = v.trim();
                        _selected = 0;
                      }),
                      onSubmitted: (_) => activate(_selected),
                      style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Search sections, projects, actions…',
                        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('Esc', style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            const Divider(height: 1),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(28),
                      child: Center(
                        child: Text('No matches for “$_query”', style: text.bodyMedium),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final item = filtered[i];
                        final selected = i == _selected;
                        return _PaletteRow(
                          item: item,
                          selected: selected,
                          onHover: () => setState(() => _selected = i),
                          onTap: () => activate(i),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaletteRow extends StatelessWidget {
  const _PaletteRow({
    required this.item,
    required this.selected,
    required this.onHover,
    required this.onTap,
  });

  final _PaletteItem item;
  final bool selected;
  final VoidCallback onHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final accent = item.accent;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      child: Material(
        color: selected ? scheme.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          onHover: (_) => onHover(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent != null ? accent.withValues(alpha: 0.18) : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, size: 20, color: accent ?? scheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.label, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        item.hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.keyboard_return_rounded, size: 16, color: selected ? scheme.onSecondaryContainer : Colors.transparent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

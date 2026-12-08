import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// Bottom sheet: light / dark / system + the eight theme colours.
Future<void> showThemeSheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => _ThemeSheet(state: state),
  );
}

class _ThemeSheet extends StatelessWidget {
  const _ThemeSheet({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return StatefulBuilder(
      builder: (context, setState) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Appearance', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined, size: 18)),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined, size: 18)),
                    ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_outlined, size: 18)),
                  ],
                  selected: {state.mode},
                  onSelectionChanged: (s) => setState(() => state.setMode(s.first)),
                ),
              ),
              const SizedBox(height: 24),
              Text('Theme colour', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                'The whole app is grown from one colour.',
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < AppState.seeds.length; i++)
                    _SeedSwatch(
                      color: AppState.seeds[i],
                      name: AppState.seedNames[i],
                      selected: state.seed == AppState.seeds[i],
                      onTap: () => state.setSeed(AppState.seeds[i]),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => state.setSeed(AppState.defaultSeed),
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Reset to blue'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeedSwatch extends StatelessWidget {
  const _SeedSwatch({
    required this.color,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: Tooltip(
        message: name,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: accentGradient(color),
              border: Border.all(color: selected ? scheme.onSurface : Colors.white.withValues(alpha: 0.7), width: selected ? 2.5 : 1.5),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: selected ? 0.45 : 0.2), blurRadius: 12, offset: const Offset(0, 5)),
              ],
            ),
            child: selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 22) : null,
          ),
        ),
      ),
    );
  }
}

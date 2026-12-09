import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/state/app_state.dart';
import 'package:flutter_cv/ui/theme_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeCvPlatform platform;

  setUp(() {
    platform = installFakePlatform();
  });

  Future<void> openSheet(WidgetTester tester, AppState state) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () => showThemeSheet(context, state),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('mode segments switch light / dark / system', (tester) async {
    final state = AppState();
    await openSheet(tester, state);

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Theme colour'), findsOneWidget);
    expect(find.text('The whole app is grown from one colour.'), findsOneWidget);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(state.mode, ThemeMode.light);
    expect(platform.storage[AppState.themeKey], 'light');

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(state.mode, ThemeMode.dark);

    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(state.mode, ThemeMode.system);
  });

  testWidgets('all eight seed swatches select colours; reset returns to blue', (tester) async {
    final state = AppState();
    await openSheet(tester, state);

    expect(AppState.seeds, hasLength(8));
    for (final name in AppState.seedNames) {
      expect(find.byTooltip(name), findsOneWidget, reason: name);
    }

    // Tap each swatch; currently selected one shows a check.
    for (var i = 0; i < AppState.seeds.length; i++) {
      await tester.tap(find.byTooltip(AppState.seedNames[i]));
      await tester.pumpAndSettle();
      expect(state.seed, AppState.seeds[i], reason: AppState.seedNames[i]);
      expect(platform.storage[AppState.seedKey], state.seedHex);
    }

    await tester.tap(find.text('Reset to blue'));
    await tester.pumpAndSettle();
    expect(state.seed, AppState.defaultSeed);
  });

  testWidgets('selected swatch renders a check; unselected renders none; tooltips', (tester) async {
    final state = AppState()..setSeed(AppState.seeds[1]); // Purple
    await openSheet(tester, state);

    final purple = find.byTooltip('Purple');
    expect(
      find.descendant(of: purple, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byTooltip('Blue'), matching: find.byIcon(Icons.check_rounded)),
      findsNothing,
    );
  });
}

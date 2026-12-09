import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  testWidgets('app main() boots the CV and binds Ctrl/⌘+K', (tester) async {
    final platform = installFakePlatform();
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    app.main();
    await tester.pumpAndSettle();

    expect(find.text(Cv.name).evaluate().isNotEmpty || find.text(Cv.shortName).evaluate().isNotEmpty, isTrue);
    expect(find.text('Portfolio'), findsWidgets);
    expect(platform.paletteShortcuts, hasLength(1));

    // The bound shortcut requests the palette.
    platform.paletteShortcuts.single();
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

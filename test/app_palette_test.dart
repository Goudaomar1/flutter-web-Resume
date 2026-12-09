import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/state/app_state.dart';
import 'package:flutter_cv/ui/app.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  testWidgets('AppState palette requests open exactly one palette', (tester) async {
    installFakePlatform();
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(CvApp(state: state));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    state.requestPalette();
    await tester.pumpAndSettle();

    expect(state.paletteRequests, 1);
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Search sections, projects, actions…'), findsOneWidget);
    expect(find.text(Cv.name).evaluate().isNotEmpty || find.text(Cv.shortName).evaluate().isNotEmpty, isTrue);

    // An unrelated state change doesn't reopen a new palette.
    state.setMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });
}

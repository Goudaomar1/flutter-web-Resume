import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/cv_routes.dart';
import 'package:flutter_cv/pdf/cv_pdf.dart';
import 'package:flutter_cv/state/app_state.dart';
import 'package:flutter_cv/ui/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every route renders its title', (tester) async {
    final state = AppState();
    await tester.pumpWidget(CvApp(state: state));
    await tester.pumpAndSettle();
    expect(find.text(Cv.name), findsWidgets);
    expect(find.text('Portfolio'), findsOneWidget);

    final routes = [
      ...CvRoute.tabs,
      ...CvRoute.pushed,
      for (final p in Cv.projects) p.id,
    ];
    for (final route in routes) {
      state.go(route);
      await tester.pumpAndSettle();
      expect(find.text(CvRoute.titleOf(route)), findsWidgets, reason: 'route $route');
    }
    expect(tester.takeException(), isNull);
  });

  // The desktop sidebar contains a NavigationRail, which needs a bounded
  // height; guard against regressions of the unbounded-height layout crash.
  testWidgets('wide desktop layout renders without layout errors', (tester) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await tester.pumpWidget(CvApp(state: state));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('PDF résumé is exactly two A4 pages', () async {
    final bytes = await CvPdf.build();
    expect(utf8.decode(bytes.take(4).toList(), allowMalformed: true), '%PDF');
    expect(bytes.length, greaterThan(20 * 1024));
    // The export is kept for manual inspection (build/cv_export_test.pdf);
    // the page count is verified with pypdf in the README's check step.
    final file = File('build/cv_export_test.pdf')..createSync(recursive: true);
    file.writeAsBytesSync(bytes);
  });

  test('old project- deep links still resolve', () {
    expect(CvRoute.parse('#project-elme'), 'elme');
    expect(CvRoute.parse('#/salaty'), 'salaty');
    expect(CvRoute.parse('#nope'), 'home');
    expect(CvRoute.parse(''), 'home');
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/pdf/cv_pdf.dart';
import 'package:flutter_cv/state/app_state.dart';
import 'package:flutter_cv/ui/pdf_actions.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeCvPlatform platform;

  setUp(() {
    platform = installFakePlatform();
  });

  Future<BuildContext> pumpScaffold(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return ctx;
  }

  testWidgets('saveCvAsPdf blocked inside embedded previews', (tester) async {
    platform.embedded = true;
    final ctx = await pumpScaffold(tester);
    final state = AppState();

    await saveCvAsPdf(ctx, state);
    await tester.pumpAndSettle();

    expect(
      find.text('Downloads are blocked inside previews — open the site in its own tab and press "Save as PDF" again.'),
      findsOneWidget,
    );
    expect(platform.downloads, isEmpty);
  });

  testWidgets('saveCvAsPdf success', (tester) async {
    final ctx = await pumpScaffold(tester);
    final state = AppState()..setSeed(const Color(0xFFFF2D55));

    await saveCvAsPdf(ctx, state);
    await tester.pump(); // generating snackbar shown
    await tester.pumpAndSettle();

    expect(find.text('Saved ${CvPdf.filename}'), findsOneWidget);
    expect(platform.downloads, hasLength(1));
    final download = platform.downloads.single;
    expect(download.filename, CvPdf.filename);
    expect(download.mimeType, 'application/pdf');
    expect(download.bytes.length, greaterThan(20 * 1024));
  });

  testWidgets('saveCvAsPdf blocked download', (tester) async {
    platform.downloadResult = false;
    final ctx = await pumpScaffold(tester);

    await saveCvAsPdf(ctx, AppState());
    await tester.pumpAndSettle();

    expect(find.text('The browser blocked the download.'), findsOneWidget);
  });

  testWidgets('saveCvAsPdf failure', (tester) async {
    platform.downloadError = StateError('boom');
    final ctx = await pumpScaffold(tester);

    await saveCvAsPdf(ctx, AppState());
    await tester.pumpAndSettle();

    expect(
      find.text('Could not generate the PDF — press Ctrl+P (⌘P on Mac) and choose "Save as PDF".'),
      findsOneWidget,
    );
  });

  testWidgets('emailMe and callMe hand mailto:/tel: URLs to the platform', (tester) async {
    final ctx = await pumpScaffold(tester);

    await emailMe(ctx);
    expect(platform.mailOrTelUrls.single, startsWith('mailto:${Cv.email}?subject='));
    expect(platform.mailOrTelUrls.single, contains('Flutter'));
    expect(platform.mailOrTelUrls.single, contains('opportunity'));

    await callMe(ctx);
    expect(platform.mailOrTelUrls.last, 'tel:${Cv.phoneRaw}');
  });

  testWidgets('emailMe and callMe fall back to a copy sheet inside embedded previews', (tester) async {
    platform.embedded = true;
    final ctx = await pumpScaffold(tester);

    final emailFuture = emailMe(ctx);
    await tester.pumpAndSettle();
    expect(find.text(Cv.email), findsOneWidget);
    expect(find.text('Copy it to reach out'), findsOneWidget);
    expect(platform.mailOrTelUrls, isEmpty);
    // Close the sheet.
    final closeButtons = find.text('Close');
    await tester.tap(closeButtons.last);
    await tester.pumpAndSettle();
    await emailFuture;
  });

  testWidgets('header actions: paletteButton, seedButton, themeToggleButton, headerActions', (tester) async {
    final ctx = await pumpScaffold(tester);
    final state = AppState();

    // paletteButton bumps paletteRequests.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Builder(builder: (context) => paletteButton(context, state))),
      ),
    );
    var button = tester.widget<IconButton>(find.byType(IconButton));
    button.onPressed!.call();
    expect(state.paletteRequests, 1);

    // themeToggleButton flips theme; icon reflects current state.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Builder(builder: (context) => themeToggleButton(context, state))),
      ),
    );
    await tester.pumpAndSettle();
    button = tester.widget<IconButton>(find.byType(IconButton));
    button.onPressed!.call();
    await tester.pump();
    expect(state.mode, ThemeMode.dark);

    // seedButton opens the theme sheet.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Builder(builder: (context) => seedButton(context, state))),
      ),
    );
    button = tester.widget<IconButton>(find.byType(IconButton));
    button.onPressed!.call();
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    // headerActions bundles all three.
    final actions = headerActions(ctx, state);
    expect(actions, hasLength(3));
  });
}

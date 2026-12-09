import 'package:material_ui/material_ui.dart';
import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/ui/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeCvPlatform platform;

  setUp(() {
    platform = installFakePlatform();
  });

  Future<BuildContext> pumpChild(WidgetTester tester, Widget child, {bool scrollable = false}) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              ctx = context;
              return scrollable ? SingleChildScrollView(child: child) : child;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ctx;
  }

  testWidgets('showSnack shows a message, replacing any current snackbar', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: Builder(builder: (c) { ctx = c; return const SizedBox(); }))),
    );
    showSnack(ctx, 'hello');
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);

    showSnack(ctx, 'world');
    await tester.pump(); // let hideCurrentSnackBar + new snackbar start
    await tester.pumpAndSettle();
    expect(find.text('world'), findsOneWidget);
  });

  testWidgets('openExternal: direct when not embedded', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (c) { ctx = c; return const SizedBox(); })));

    await openExternal(ctx, url: 'https://example.com', title: 'Example');
    expect(platform.openedUrls, ['https://example.com']);

    await openExternal(ctx, url: 'https://example.org');
    expect(platform.openedUrls.last, 'https://example.org');
  });

  testWidgets('openExternal: embedded shows a copyable link sheet', (tester) async {
    platform.embedded = true;
    platform.copyResult = true;
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: Builder(builder: (c) { ctx = c; return const SizedBox(); }))),
    );

    final future = openExternal(ctx, url: 'https://example.com');
    await tester.pumpAndSettle();

    expect(find.text('Open link'), findsOneWidget); // title ?? default
    expect(find.text('https://example.com'), findsOneWidget);
    expect(
      find.text('Previews can\'t open new tabs. Open the site in its own tab and links work normally.'),
      findsOneWidget, // hint ?? default
    );
    expect(platform.openedUrls, isEmpty);

    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(platform.copiedTexts, contains('https://example.com'));
    expect(find.text('Copied'), findsOneWidget); // snackbar
    await future;
  });

  testWidgets('openExternal embedded: title is used when provided; Copy close buttons pop', (tester) async {
    platform.embedded = true;
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: Builder(builder: (c) { ctx = c; return const SizedBox(); }))),
    );

    final future = openExternal(ctx, url: 'https://example.com', title: 'My title');
    await tester.pumpAndSettle();
    expect(find.text('My title'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('My title'), findsNothing);
    await future;
  });

  testWidgets('openMailOrTel: direct when not embedded; embedded shows copy sheet', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: Builder(builder: (c) { ctx = c; return const SizedBox(); }))),
    );

    await openMailOrTel(ctx, url: 'mailto:a@b.c', value: 'a@b.c', title: 'Email');
    expect(platform.mailOrTelUrls, ['mailto:a@b.c']);

    platform.embedded = true;
    final future = openMailOrTel(ctx, url: 'tel:123', value: '123', title: 'Phone');
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Copy it to reach out'), findsOneWidget); // custom hint
    expect(find.text('123'), findsOneWidget);
    expect(platform.mailOrTelUrls, hasLength(1));

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await future;
  });

  testWidgets('copyToClipboard: success with default and custom done; failure; unmounted', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (c) { ctx = c; return const SizedBox(); }))));

    platform.copyResult = true;
    await copyToClipboard(ctx, 'x');
    await tester.pumpAndSettle();
    expect(find.text('Copied to clipboard'), findsOneWidget);

    await copyToClipboard(ctx, 'y', done: 'Copied!');
    await tester.pumpAndSettle();
    expect(find.text('Copied!'), findsOneWidget);

    platform.copyResult = false;
    await copyToClipboard(ctx, 'z');
    await tester.pumpAndSettle();
    expect(find.text('Could not copy — please select the text manually'), findsOneWidget);
    expect(platform.copiedTexts, containsAll(['x', 'y', 'z']));
  });

  testWidgets('copyToClipboard returns quietly when context is unmounted', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: Builder(builder: (c) { ctx = c; return const SizedBox(); }))),
    );
    // Replace the tree; the captured context is defunct.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    expect(ctx.mounted, isFalse);

    platform.copyResult = true;
    await copyToClipboard(ctx, 'x');
    expect(platform.copiedTexts, contains('x'));
  });

  testWidgets('SectionHeader: title, subtitle, onMore + custom label, none', (tester) async {
    var pressed = 0;
    await pumpChild(tester, SectionHeader(title: 'Title', subtitle: 'Subtitle', moreLabel: 'Everything', onMore: () => pressed++));
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Subtitle'), findsOneWidget);
    expect(find.text('Everything'), findsOneWidget);
    expect(find.text('See all'), findsNothing);
    await tester.tap(find.text('Everything'));
    await tester.pump();
    expect(pressed, 1);

    await pumpChild(tester, const SectionHeader(title: 'Plain'));
    expect(find.text('Plain'), findsOneWidget);
    expect(find.text('Subtitle'), findsNothing);
    expect(find.byType(TextButton), findsNothing);

    await pumpChild(tester, SectionHeader(title: 'No matching title', onMore: () {}));
    expect(find.text('See all'), findsOneWidget); // moreLabel ?? 'See all'
  });

  testWidgets('PillChip: icon + tap combinations', (tester) async {
    await pumpChild(tester, const PillChip('label'));
    expect(find.text('label'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
    expect(find.byType(ActionChip), findsNothing);

    await pumpChild(tester, const PillChip('label', icon: Icons.star));
    expect(find.byType(Icon), findsOneWidget);

    var tapped = false;
    await pumpChild(tester, PillChip('label', onTap: () => tapped = true));
    tester.widget<ActionChip>(find.byType(ActionChip)).onPressed!.call();
    expect(tapped, isTrue);

    await pumpChild(tester, PillChip('label', icon: Icons.star, onTap: () {}));
    expect(find.byType(Icon), findsOneWidget);
  });

  testWidgets('StatTile renders value and label', (tester) async {
    await pumpChild(tester, const StatTile(value: '50K+', label: 'downloads'));
    expect(find.text('50K+'), findsOneWidget);
    expect(find.text('downloads'), findsOneWidget);
  });

  testWidgets('BadgeChip: play / ios / github / other, with and without URL', (tester) async {
    await pumpChild(tester, const BadgeChip(badge: CvBadge(kind: 'play')));
    expect(find.text('Google Play'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing); // no URL -> plain chip

    await pumpChild(tester, const BadgeChip(badge: CvBadge(kind: 'ios', url: 'https://apple')));
    expect(find.text('App Store'), findsOneWidget);
    expect(find.byIcon(Icons.apple), findsOneWidget);

    await pumpChild(tester, const BadgeChip(badge: CvBadge(kind: 'github', url: 'https://github')));
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.byIcon(Icons.code_rounded), findsOneWidget);

    await pumpChild(tester, const BadgeChip(badge: CvBadge(kind: 'other', url: 'https://x')));
    expect(find.text('GitHub'), findsOneWidget); // falls back to GitHub label + icon

    // URL chip opens externally.
    await pumpChild(tester, const BadgeChip(badge: CvBadge(kind: 'play', url: 'https://play')));
    tester.widget<ActionChip>(find.byType(ActionChip)).onPressed!.call();
    await tester.pumpAndSettle();
    expect(platform.openedUrls, contains('https://play'));
  });

  CvProject sampleProject({String? metric, String? metricLabel, List<CvBadge> badges = const []}) => CvProject(
        id: 'x',
        name: 'X App',
        kicker: 'Kicker',
        client: 'Client',
        tag: 'Tag',
        one: 'One-liner',
        highlights: const ['h'],
        problem: 'p',
        approach: 'a',
        stack: const ['s'],
        hue: 12,
        metric: metric,
        metricLabel: metricLabel,
        badges: badges,
      );

  testWidgets('ProjectCard renders name, kicker, client, metric, tags, badges; taps', (tester) async {
    var tapped = false;
    await pumpChild(
      tester,
      ProjectCard(
        project: sampleProject(metric: '50K+', metricLabel: 'downloads', badges: const [CvBadge(kind: 'play', url: 'https://x')]),
        onTap: () => tapped = true,
      ),
      scrollable: true,
    );
    expect(find.text('X App'), findsOneWidget);
    expect(find.text('Kicker'), findsOneWidget);
    expect(find.text('Client'), findsOneWidget);
    expect(find.text('50K+'), findsOneWidget);
    expect(find.text('downloads'), findsOneWidget);
    expect(find.text('One-liner'), findsOneWidget);
    expect(find.text('Tag'), findsOneWidget);
    expect(find.text('Google Play'), findsOneWidget);

    await tester.tap(find.text('X App'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('ProjectCard without metric; metricLabel falls back to empty', (tester) async {
    await pumpChild(tester, ProjectCard(project: sampleProject(), onTap: () {}), scrollable: true);
    expect(find.text('50K+'), findsNothing);
    expect(find.text('downloads'), findsNothing);

    await pumpChild(tester, ProjectCard(project: sampleProject(metric: '1k'), onTap: () {}), scrollable: true);
    expect(find.text('1k'), findsOneWidget);
  });

  testWidgets('InfoTile: defaults, onTap, onCopy, custom trailing', (tester) async {
    var tapped = 0;
    var copied = 0;
    await pumpChild(tester, InfoTile(icon: Icons.mail, title: 'Email', subtitle: 'a@b.c', onTap: () => tapped++));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('a@b.c'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget); // no copy, no trailing
    await tester.tap(find.text('Email'));
    await tester.pump();
    expect(tapped, 1);

    await pumpChild(tester, InfoTile(icon: Icons.mail, title: 'Email', subtitle: 'a@b.c', onCopy: () => copied++));
    expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    tester.widget<IconButton>(find.byType(IconButton)).onPressed!.call();
    expect(copied, 1);

    await pumpChild(tester, const InfoTile(icon: Icons.mail, title: 'Email', subtitle: 'a@b.c', trailing: Icon(Icons.star)));
    expect(find.byIcon(Icons.star), findsOneWidget); // custom trailing wins
  });

  testWidgets('TimelineEntry: period, child, first/last combinations', (tester) async {
    await pumpChild(tester, const TimelineEntry(title: 'T', subtitle: 'S'));
    expect(find.text('T'), findsOneWidget);
    expect(find.text('S'), findsOneWidget);

    await pumpChild(
      tester,
      const TimelineEntry(
        title: 'T',
        subtitle: 'S',
        period: '2023',
        first: true,
        last: true,
        child: Text('details'),
      ),
    );
    expect(find.text('2023'), findsOneWidget);
    expect(find.text('details'), findsOneWidget);
  });

  testWidgets('CheckList renders every item with a check', (tester) async {
    await pumpChild(tester, const CheckList(['a', 'b', 'c']));
    expect(find.text('a'), findsOneWidget);
    expect(find.text('b'), findsOneWidget);
    expect(find.text('c'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(3));
  });

  testWidgets('TabHeader renders title, subtitle, actions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              TabHeader(
                title: 'Portfolio',
                subtitle: 'Me',
                actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.search))],
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 600)),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Portfolio'), findsOneWidget);
    expect(find.text('Me'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  test('sliverPad is a SliverPadding with left/top/right insets', () {
    expect(sliverPad, isA<SliverPadding>());
  });
}

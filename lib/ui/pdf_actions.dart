import 'package:material_ui/material_ui.dart';

import '../cv_data.dart';
import '../pdf/cv_pdf.dart';
import '../platform/cv_platform.dart';
import '../state/app_state.dart';
import 'theme_sheet.dart';
import 'widgets.dart';

/// "Save as PDF": generates the A4 résumé on the fly and downloads it. In a
/// sandboxed preview downloads are blocked, so explain instead of failing
/// silently.
Future<void> saveCvAsPdf(BuildContext context, AppState state) async {
  final messenger = ScaffoldMessenger.of(context);
  final platform = CvPlatform.instance;
  if (platform.isEmbedded) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Downloads are blocked inside previews — open the site in its own tab and press "Save as PDF" again.',
          ),
        ),
      );
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Generating your PDF…'), duration: Duration(seconds: 1)),
    );
  try {
    final bytes = await CvPdf.build(accentHex: state.seedHex);
    final saved = await platform.downloadBytes(bytes, CvPdf.filename, 'application/pdf');
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(saved ? 'Saved ${CvPdf.filename}' : 'The browser blocked the download.'),
        ),
      );
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Could not generate the PDF — press Ctrl+P (⌘P on Mac) and choose "Save as PDF".'),
        ),
      );
  }
}

Future<void> emailMe(BuildContext context) => openMailOrTel(
      context,
      url: 'mailto:${Cv.email}?subject=${Uri.encodeQueryComponent('Flutter opportunity')}',
      value: Cv.email,
      title: 'Email',
    );

Future<void> callMe(BuildContext context) => openMailOrTel(
      context,
      url: 'tel:${Cv.phoneRaw}',
      value: Cv.phone,
      title: 'Phone',
    );

Widget themeToggleButton(BuildContext context, AppState state) {
  final dark = state.isDark(context);
  return IconButton(
    tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
    onPressed: () => state.toggleTheme(context),
    icon: Icon(dark ? Icons.light_mode_rounded : Icons.dark_mode_outlined, size: 22),
  );
}

Widget paletteButton(BuildContext context, AppState state) => IconButton(
      tooltip: 'Search · Ctrl/⌘ K',
      onPressed: state.requestPalette,
      icon: const Icon(Icons.search_rounded, size: 22),
    );

Widget seedButton(BuildContext context, AppState state) => IconButton(
      tooltip: 'Theme colour',
      onPressed: () => showThemeSheet(context, state),
      icon: const Icon(Icons.palette_outlined, size: 22),
    );

/// Standard actions for every tab header: search, theme colour, dark mode.
List<Widget> headerActions(BuildContext context, AppState state) => [
      paletteButton(context, state),
      seedButton(context, state),
      themeToggleButton(context, state),
    ];

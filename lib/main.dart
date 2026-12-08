import 'package:material_ui/material_ui.dart';

import 'platform/cv_platform.dart';
import 'state/app_state.dart';
import 'ui/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  // Ctrl/⌘+K is handled on the DOM so the browser's own shortcut is cancelled.
  CvPlatform.instance.bindPaletteShortcut(state.requestPalette);
  runApp(CvApp(state: state));
}

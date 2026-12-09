import 'dart:typed_data';

import 'cv_platform_stub.dart'
    if (dart.library.js_interop) 'cv_platform_web.dart' as impl;

/// The handful of browser features the CV needs, behind one interface so the
/// widget tests can run without a browser.
abstract class CvPlatform {
  static CvPlatform? _instance;

  static CvPlatform get instance => _instance ??= impl.createPlatform();

  /// Test hook: replace (or reset, with `null`) the platform instance.
  static void setInstanceForTesting(CvPlatform? platform) => _instance = platform;

  /// True on the web build.
  bool get isWeb;

  /// True when the app runs inside a sandboxed iframe (in-app previews), where
  /// popups, downloads, `mailto:` and `tel:` are blocked by the browser.
  bool get isEmbedded;

  /// Opens an https URL in a new tab.
  void openUrl(String url);

  /// Triggers a `mailto:` / `tel:` handler.
  void openMailOrTel(String url);

  /// Ctrl/⌘+K — bound on the DOM so the browser's own shortcut is cancelled.
  void bindPaletteShortcut(void Function() onTriggered);

  Future<bool> copyText(String text);

  String? localGet(String key);

  void localSet(String key, String value);

  void setTitle(String title);

  /// Downloads `bytes` as `filename`. Returns false when the browser blocks it.
  Future<bool> downloadBytes(Uint8List bytes, String filename, String mimeType);
}

import 'dart:typed_data';

import 'cv_platform.dart';

/// Used when the app is compiled for anything other than the web (tests).
CvPlatform createPlatform() => StubCvPlatform();

class StubCvPlatform implements CvPlatform {
  final Map<String, String> _storage = {};

  @override
  bool get isWeb => false;
  @override
  bool get isEmbedded => false;
  @override
  void openUrl(String url) {}
  @override
  void openMailOrTel(String url) {}
  @override
  void bindPaletteShortcut(void Function() onTriggered) {}
  @override
  Future<bool> copyText(String text) async => false;
  @override
  String? localGet(String key) => _storage[key];
  @override
  void localSet(String key, String value) => _storage[key] = value;
  @override
  void setTitle(String title) {}
  @override
  Future<bool> downloadBytes(Uint8List bytes, String filename, String mimeType) async =>
      false;
}

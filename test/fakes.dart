import 'dart:typed_data';

import 'package:flutter_cv/platform/cv_platform.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory [CvPlatform] for tests; every call is recorded.
class FakeCvPlatform implements CvPlatform {
  bool embedded = false;
  bool web = false;
  bool copyResult = true;
  bool downloadResult = true;
  Object? downloadError;

  final storage = <String, String>{};
  final openedUrls = <String>[];
  final mailOrTelUrls = <String>[];
  final copiedTexts = <String>[];
  final downloads = <({Uint8List bytes, String filename, String mimeType})>[];
  final paletteShortcuts = <void Function()>[];
  String title = '';

  @override
  bool get isWeb => web;
  @override
  bool get isEmbedded => embedded;
  @override
  void openUrl(String url) => openedUrls.add(url);
  @override
  void openMailOrTel(String url) => mailOrTelUrls.add(url);
  @override
  void bindPaletteShortcut(void Function() onTriggered) => paletteShortcuts.add(onTriggered);
  @override
  Future<bool> copyText(String text) async {
    copiedTexts.add(text);
    return copyResult;
  }

  @override
  String? localGet(String key) => storage[key];
  @override
  void localSet(String key, String value) => storage[key] = value;
  @override
  void setTitle(String title) => this.title = title;
  @override
  Future<bool> downloadBytes(Uint8List bytes, String filename, String mimeType) async {
    if (downloadError != null) throw downloadError!;
    downloads.add((bytes: bytes, filename: filename, mimeType: mimeType));
    return downloadResult;
  }
}

FakeCvPlatform installFakePlatform() {
  final fake = FakeCvPlatform();
  CvPlatform.setInstanceForTesting(fake);
  addTearDown(() => CvPlatform.setInstanceForTesting(null));
  return fake;
}

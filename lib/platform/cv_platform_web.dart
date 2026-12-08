import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

import 'cv_platform.dart';

/// Browser implementation (Flutter web only — selected by conditional import).
CvPlatform createPlatform() => WebCvPlatform();

class WebCvPlatform implements CvPlatform {
  @override
  bool get isWeb => true;

  @override
  bool get isEmbedded => web.window.location.ancestorOrigins.length > 0;

  @override
  void openUrl(String url) {
    web.window.open(url, '_blank', 'noopener,noreferrer');
  }

  @override
  void openMailOrTel(String url) {
    web.window.location.href = url;
  }

  @override
  void bindPaletteShortcut(void Function() onTriggered) {
    web.window.addEventListener('keydown', ((web.KeyboardEvent e) {
      final isK = e.key.toLowerCase() == 'k';
      if (isK && (e.ctrlKey || e.metaKey) && !e.shiftKey && !e.altKey) {
        e.preventDefault();
        onTriggered();
      }
    }).toJS);
  }

  @override
  Future<bool> copyText(String text) async {
    try {
      await web.window.navigator.clipboard.writeText(text).toDart;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  String? localGet(String key) {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  @override
  void localSet(String key, String value) {
    try {
      web.window.localStorage.setItem(key, value);
    } catch (_) {
      // Storage can be unavailable (private mode, blocked third-party data).
    }
  }

  @override
  void setTitle(String title) {
    web.document.title = title;
  }

  @override
  Future<bool> downloadBytes(
    Uint8List bytes,
    String filename,
    String mimeType,
  ) async {
    try {
      final blob = web.Blob(
        <JSAny>[bytes.toJS].toJS,
        web.BlobPropertyBag(type: mimeType),
      );
      final url = web.URL.createObjectURL(blob);
      final a = web.document.createElement('a') as web.HTMLAnchorElement;
      a.href = url;
      a.download = filename;
      a.style.display = 'none';
      web.document.body?.appendChild(a);
      a.click();
      a.remove();
      // Keep the object URL alive long enough for the download to start.
      unawaited(
        Future<void>.delayed(const Duration(seconds: 10), () {
          web.URL.revokeObjectURL(url);
        }),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

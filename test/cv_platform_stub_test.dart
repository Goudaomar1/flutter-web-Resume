import 'dart:typed_data';

import 'package:flutter_cv/platform/cv_platform.dart';
import 'package:flutter_cv/platform/cv_platform_stub.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => CvPlatform.setInstanceForTesting(null));

  test('createPlatform returns a working stub', () async {
    final p = createPlatform();
    expect(p, isA<StubCvPlatform>());
    expect(p.isWeb, isFalse);
    expect(p.isEmbedded, isFalse);

    // No-op outputs.
    p.openUrl('https://example.com');
    p.openMailOrTel('mailto:a@b.c');
    p.bindPaletteShortcut(() => fail('stub must not trigger'));
    p.setTitle('title');
    expect(await p.downloadBytes(Uint8List(0), 'x.pdf', 'application/pdf'), isFalse);
    expect(await p.copyText('hello'), isFalse);

    // Local storage round-trip.
    expect(p.localGet('k'), isNull);
    p.localSet('k', 'v');
    expect(p.localGet('k'), 'v');
    p.localSet('k', 'v2');
    expect(p.localGet('k'), 'v2');
  });

  test('CvPlatform.instance caches one instance; test hook replaces and resets', () {
    CvPlatform.setInstanceForTesting(null);
    final first = CvPlatform.instance;
    expect(identical(first, CvPlatform.instance), isTrue);
    expect(first, isA<StubCvPlatform>());

    final fake = createPlatform();
    CvPlatform.setInstanceForTesting(fake);
    expect(identical(CvPlatform.instance, fake), isTrue);

    CvPlatform.setInstanceForTesting(null);
    expect(identical(CvPlatform.instance, first), isFalse);
  });
}

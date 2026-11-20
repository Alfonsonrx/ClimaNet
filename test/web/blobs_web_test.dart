@TestOn('browser')
library;

import 'package:climanet/blobs_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

void main() {
  setUp(() => web.window.localStorage.clear());

  test('008 FR-4.a a write is read back by a new Blobs, under climanet/<name>', () {
    expect(Blobs().write('settings.json', '{"broker":"b"}'), isTrue);
    expect(Blobs().read('settings.json'), '{"broker":"b"}');
    expect(web.window.localStorage.getItem('climanet/settings.json'), '{"broker":"b"}');
  });

  test('008 FR-4.a a missing name reads null', () {
    expect(Blobs().read('history.json'), isNull);
  });

  test('008 FR-4.c a write over the quota returns false, nothing thrown', () {
    expect(Blobs().write('history.json', 'x' * (12 * 1024 * 1024)), isFalse);
    expect(Blobs().read('history.json'), isNull);
  });
}

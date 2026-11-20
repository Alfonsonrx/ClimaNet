import 'dart:io';

import 'package:climanet/history.dart';
import 'package:climanet/blobs.dart';
import 'package:climanet/persist.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  final now = DateTime(2026, 11, 18, 14, 20);

  setUp(() => dir = Directory.systemTemp.createTempSync());
  tearDown(() => dir.deleteSync(recursive: true));

  File file() => File('${dir.path}/history.json');

  test('005 FR-1.e saved history is restored on load', () {
    final h = History()
      ..add(now, temp: 24.5, hum: 70, counted: true, opening: true)
      ..add(now.subtract(const Duration(hours: 3)), counted: true);
    saveHistory(Blobs(dir), h, now);
    expect(loadHistory(Blobs(dir)).toJson(), h.toJson());
    expect(dir.listSync().map((e) => e.uri.pathSegments.last), ['history.json']);
  });

  test('005 FR-1.e missing or corrupt file → empty history, replaced on the next save', () {
    expect(loadHistory(Blobs(dir)).rows, isEmpty);
    file().writeAsStringSync('{"v":1,"rows":[{"m":');
    expect(loadHistory(Blobs(dir)).rows, isEmpty);
    file().writeAsStringSync('[1,2]');
    expect(loadHistory(Blobs(dir)).rows, isEmpty);
    saveHistory(Blobs(dir), History()..add(now, temp: 1), now);
    expect(loadHistory(Blobs(dir)).rows, hasLength(1));
  });

  test('005 FR-1.d saving discards buckets older than 7 days', () {
    final h = History()
      ..add(now.subtract(const Duration(days: 8)), temp: 1)
      ..add(now.subtract(const Duration(days: 6)), temp: 2);
    saveHistory(Blobs(dir), h, now);
    expect(loadHistory(Blobs(dir)).rows.values.map((b) => b.ts), [2.0]);
  });

  test('005 size: a week of one reading every 5 s stays under 1 MB', () {
    final h = History();
    for (var k = 0; k < 7 * 24 * 60; k++) {
      final t = now.subtract(Duration(minutes: k));
      for (var i = 0; i < 12; i++) {
        h.add(t, temp: 23.456789, hum: 67.891234, counted: true);
      }
    }
    saveHistory(Blobs(dir), h, now);
    expect(file().lengthSync(), lessThan(1024 * 1024));
  });
}

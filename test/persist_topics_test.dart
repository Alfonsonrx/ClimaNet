import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/blobs.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/topics.dart';

void main() {
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync();
  });

  tearDown(() {
    dir.deleteSync(recursive: true);
  });

  Map<String, Object> invalidPrefixJson() {
    final j = Map<String, Object>.from(TopicSet.defaults.toJson());
    j['prefix'] = '';
    j['suffixes'] = {for (final k in TopicKey.values) k.key: ''};
    return j;
  }

  test('006 FR-1.d save then load restores the saved set', () {
    final t2 = TopicSet.defaults
        .withPrefix('e2/')
        .withSuffix(TopicKey.temp, 't2');
    saveTopics(Blobs(dir), t2);
    expect(loadTopics(Blobs(dir)), t2);
  });

  test('006 FR-1.d empty dir → defaults', () {
    expect(loadTopics(Blobs(dir)), TopicSet.defaults);
  });

  test('006 FR-1.d invalid json → defaults', () {
    File('${dir.path}/topics.json').writeAsStringSync('not json');
    expect(loadTopics(Blobs(dir)), TopicSet.defaults);
  });

  test('006 FR-1.d wrong shape {"prefix":""} → defaults', () {
    File('${dir.path}/topics.json').writeAsStringSync('{"prefix":""}');
    expect(loadTopics(Blobs(dir)), TopicSet.defaults);
  });

  test('006 FR-1.d valid shape but invalid prefix "" → defaults', () {
    File('${dir.path}/topics.json').writeAsStringSync(jsonEncode(invalidPrefixJson()));
    expect(loadTopics(Blobs(dir)), TopicSet.defaults);
  });
}

import 'dart:convert';
import 'dart:io';

import 'package:climanet/history.dart';
import 'package:climanet/topics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/blobs.dart';
import 'package:climanet/persist.dart';

void main() {
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync();
  });

  tearDown(() {
    dir.deleteSync(recursive: true);
  });

  test('002 FR-1.a empty dir → defaults', () {
    final s = loadSettings(Blobs(dir), web: false);
    expect(s.broker, 'broker.hivemq.com');
    expect(s.port, 1883);
    expect(s.clientId, matches(RegExp(r'^climanet-app-[0-9a-f]{4}$')));
  });

  test('002 FR-1.a invalid json → defaults', () {
    File('${dir.path}/settings.json').writeAsStringSync('not json');
    final s = loadSettings(Blobs(dir), web: false);
    expect(s.broker, 'broker.hivemq.com');
    expect(s.port, 1883);
    expect(s.clientId, matches(RegExp(r'^climanet-app-[0-9a-f]{4}$')));
  });

  test('002 FR-1.b save then load round-trips', () {
    saveSettings(Blobs(dir), const Settings(broker: 'b.example.com', port: 1884, clientId: 'x'), web: false);
    final s = loadSettings(Blobs(dir), web: false);
    expect(s.broker, 'b.example.com');
    expect(s.port, 1884);
    expect(s.clientId, 'x');
  });

  test('008 FR-3.b installed, saved settings → broker, port, client ID and style kept', () {
    File('${dir.path}/settings.json').writeAsStringSync(jsonEncode({'broker': 'x', 'port': 1884, 'clientId': 'y', 'style': 'original'}));
    final s = loadSettings(Blobs(dir), web: false);
    expect((s.broker, s.port, s.clientId, s.style), ('x', 1884, 'y', AppStyle.original));
  });

  test('008 FR-3.i a settings.json written with transport and path keys loads, the keys ignored', () {
    final old = {'broker': 'x', 'port': 8083, 'clientId': 'y', 'style': 'original', 'transport': 'ws', 'path': '/ws'};
    File('${dir.path}/settings.json').writeAsStringSync(jsonEncode(old));
    for (final web in [false, true]) {
      final s = loadSettings(Blobs(dir), web: web);
      expect((s.broker, s.port, s.style), ('x', 8083, AppStyle.original), reason: 'web: $web');
      expect(s.clientId, web ? matches(RegExp(r'^climanet-web-[0-9a-f]{4}$')) : 'y');
    }
    saveSettings(Blobs(dir), loadSettings(Blobs(dir), web: false), web: false);
    final saved = jsonDecode(File('${dir.path}/settings.json').readAsStringSync()) as Map;
    expect(saved.keys, unorderedEquals(['broker', 'port', 'clientId', 'style']));
  });

  test('008 FR-3.c installed, nothing saved → hivemq, 1883, app id', () {
    final s = loadSettings(Blobs(dir), web: false);
    expect((s.broker, s.port), ('broker.hivemq.com', 1883));
    expect(s.clientId, matches(RegExp(r'^climanet-app-[0-9a-f]{4}$')));
  });

  test('008 FR-4.e files written by the version before 008 load through Blobs', () {
    void put(String name, String text) => File('${dir.path}/$name').writeAsStringSync(text);
    // 006 and earlier: no style; 007: with style. Exactly what that persist.dart wrote.
    put('settings.json', '{"broker":"b.example.com","port":1884,"clientId":"x"}');
    var s = loadSettings(Blobs(dir), web: false);
    expect((s.broker, s.port, s.clientId, s.style), ('b.example.com', 1884, 'x', AppStyle.tech));
    put('settings.json', '{"broker":"b.example.com","port":1884,"clientId":"x","style":"original"}');
    s = loadSettings(Blobs(dir), web: false);
    expect((s.broker, s.port, s.clientId, s.style), ('b.example.com', 1884, 'x', AppStyle.original));
    final topics = TopicSet.defaults.withPrefix('e2/');
    put('topics.json', jsonEncode(topics.toJson()));
    expect(loadTopics(Blobs(dir)), topics);
    final h = History()..add(DateTime(2026, 11, 18, 14, 20), temp: 24.5, counted: true);
    put('history.json', jsonEncode(h.toJson()));
    expect(loadHistory(Blobs(dir)).toJson(), h.toJson());
  });

  test('008 FR-4.d a write the file system refuses returns false, nothing thrown', () {
    final gone = Blobs(Directory('${dir.path}/missing'));
    expect(saveSettings(gone, const Settings(broker: 'b', port: 1, clientId: 'c'), web: false), isFalse);
    expect(saveTopics(gone, TopicSet.defaults), isFalse);
    expect(saveHistory(gone, History()), isFalse);
    expect(saveTopics(Blobs(dir), TopicSet.defaults), isTrue);
  });
}

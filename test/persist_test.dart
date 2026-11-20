import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
    final s = loadSettings(dir, web: false);
    expect(s.broker, 'broker.hivemq.com');
    expect(s.port, 1883);
    expect(s.clientId, matches(RegExp(r'^climanet-app-[0-9a-f]{4}$')));
  });

  test('002 FR-1.a invalid json → defaults', () {
    File('${dir.path}/settings.json').writeAsStringSync('not json');
    final s = loadSettings(dir, web: false);
    expect(s.broker, 'broker.hivemq.com');
    expect(s.port, 1883);
    expect(s.clientId, matches(RegExp(r'^climanet-app-[0-9a-f]{4}$')));
  });

  test('002 FR-1.b save then load round-trips', () {
    saveSettings(dir, const Settings(broker: 'b.example.com', port: 1884, clientId: 'x'), web: false);
    final s = loadSettings(dir, web: false);
    expect(s.broker, 'b.example.com');
    expect(s.port, 1884);
    expect(s.clientId, 'x');
  });

  test('008 FR-3.b installed, saved without transport → tcp, /mqtt, the rest kept', () {
    File('${dir.path}/settings.json').writeAsStringSync(jsonEncode({'broker': 'x', 'port': 1884, 'clientId': 'y', 'style': 'original'}));
    final s = loadSettings(dir, web: false);
    expect((s.transport, s.path, s.broker, s.port, s.clientId, s.style),
        (Transport.tcp, '/mqtt', 'x', 1884, 'y', AppStyle.original));
  });

  test('008 FR-3.c installed, nothing saved → hivemq, tcp, 1883, /mqtt, app id', () {
    final s = loadSettings(dir, web: false);
    expect((s.broker, s.transport, s.port, s.path), ('broker.hivemq.com', Transport.tcp, 1883, '/mqtt'));
    expect(s.clientId, matches(RegExp(r'^climanet-app-[0-9a-f]{4}$')));
  });
}

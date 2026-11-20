import 'dart:convert';
import 'dart:io';

import 'package:climanet/blobs.dart';
import 'package:climanet/persist.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync());
  tearDown(() => dir.deleteSync(recursive: true));

  void store(Map<String, Object?> m) => File('${dir.path}/settings.json').writeAsStringSync(jsonEncode(m));
  Map<String, Object?> stored() => jsonDecode(File('${dir.path}/settings.json').readAsStringSync());

  const wss = Settings(broker: 'b.example.com', port: 8084, clientId: 'c', transport: Transport.wss);

  test('008 FR-2.e known brokers fill the port per transport; others none', () {
    expect(portFor('broker.emqx.io', Transport.wss), 8084);
    expect(portFor('broker.emqx.io', Transport.ws), 8083);
    expect(portFor('broker.emqx.io', Transport.tcp), 1883);
    expect(portFor('broker.hivemq.com', Transport.ws), 8000);
    expect(portFor('broker.hivemq.com', Transport.wss), 8884);
    expect(portFor(' broker.hivemq.com ', Transport.tcp), 1883);
    expect(portFor('b.example.com', Transport.wss), isNull);
  });

  test('008 FR-2.h target: ws/wss URL with port and path; tcp unchanged', () {
    expect(wss.target, 'wss://b.example.com:8084/mqtt');
    expect(wss.copyWith(transport: Transport.ws, port: 8083, path: '/ws').target, 'ws://b.example.com:8083/ws');
    expect(wss.copyWith(transport: Transport.tcp, port: 1883).target, 'b.example.com:1883');
  });

  test('008 FR-2.i wsUrl leaves the port to the client', () {
    expect(wss.wsUrl, 'wss://b.example.com/mqtt');
    expect(wss.copyWith(transport: Transport.ws, path: '/').wsUrl, 'ws://b.example.com/');
  });

  test('008 FR-3.h copyWith keeps every field it does not name', () {
    final s = wss.copyWith(path: '/ws').copyWith(style: AppStyle.original);
    expect((s.broker, s.port, s.clientId, s.transport, s.path, s.style),
        ('b.example.com', 8084, 'c', Transport.wss, '/ws', AppStyle.original));
  });

  test('008 FR-3.a browser, nothing saved → emqx, wss, 8084, /mqtt', () {
    final s = loadSettings(Blobs(dir), web: true);
    expect((s.broker, s.transport, s.port, s.path), ('broker.emqx.io', Transport.wss, 8084, '/mqtt'));
  });

  test('008 FR-3.f browser: a new web id at every load, never the saved one', () {
    store({'broker': 'b.example.com', 'port': 8083, 'clientId': 'y', 'transport': 'ws', 'path': '/ws'});
    final a = loadSettings(Blobs(dir), web: true);
    final b = loadSettings(Blobs(dir), web: true);
    for (final s in [a, b]) {
      expect(s.clientId, matches(RegExp(r'^climanet-web-[0-9a-f]{4}$')));
      expect((s.broker, s.port, s.transport, s.path), ('b.example.com', 8083, Transport.ws, '/ws'));
    }
  });

  test('008 FR-3.g browser saves no client ID; installed does', () {
    saveSettings(Blobs(dir), wss, web: true);
    expect(stored().containsKey('clientId'), isFalse);
    expect(stored()['transport'], 'wss');
    expect(stored()['path'], '/mqtt');
    saveSettings(Blobs(dir), wss, web: false);
    expect(stored()['clientId'], 'c');
    final s = loadSettings(Blobs(dir), web: false);
    expect((s.transport, s.path, s.clientId), (Transport.wss, '/mqtt', 'c'));
  });
}

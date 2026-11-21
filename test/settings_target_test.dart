import 'dart:convert';
import 'dart:io';

import 'package:climanet/blobs.dart';
import 'package:climanet/mqtt_client_io.dart';
import 'package:climanet/persist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync());
  tearDown(() => dir.deleteSync(recursive: true));

  void store(Map<String, Object?> m) => File('${dir.path}/settings.json').writeAsStringSync(jsonEncode(m));
  Map<String, Object?> stored() => jsonDecode(File('${dir.path}/settings.json').readAsStringSync());

  const s0 = Settings(broker: 'b.example.com', port: 8084, clientId: 'c');

  test('008 FR-3.a browser, nothing saved → emqx, 8084', () {
    final s = loadSettings(Blobs(dir), web: true);
    expect((s.broker, s.port), ('broker.emqx.io', 8084));
  });

  test('008 FR-3.f browser: a new web id at every load, never the saved one', () {
    store({'broker': 'b.example.com', 'port': 8084, 'clientId': 'y'});
    final a = loadSettings(Blobs(dir), web: true);
    final b = loadSettings(Blobs(dir), web: true);
    for (final s in [a, b]) {
      expect(s.clientId, matches(RegExp(r'^climanet-web-[0-9a-f]{4}$')));
      expect((s.broker, s.port), ('b.example.com', 8084));
    }
  });

  test('008 FR-3.g browser saves no client ID; installed does', () {
    saveSettings(Blobs(dir), s0, web: true);
    expect(stored().containsKey('clientId'), isFalse);
    expect((stored()['broker'], stored()['port']), ('b.example.com', 8084));
    saveSettings(Blobs(dir), s0, web: false);
    expect(stored()['clientId'], 'c');
    expect(loadSettings(Blobs(dir), web: false).clientId, 'c');
  });

  test('008 FR-2.m installed: plain MQTT on TCP to the broker on the saved port', () {
    final c = makeClient(s0);
    expect((c.server, c.port, c.clientIdentifier), ('b.example.com', 8084, 'c'));
    expect(c, isA<MqttServerClient>().having((x) => x.useWebSocket, 'useWebSocket', false));
  });
}

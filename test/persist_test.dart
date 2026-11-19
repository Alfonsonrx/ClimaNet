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
    final s = loadSettings(dir);
    expect(s.broker, 'broker.hivemq.com');
    expect(s.port, 1883);
    expect(s.clientId, matches(RegExp(r'^climanet-app-[0-9a-f]{4}$')));
  });

  test('002 FR-1.a invalid json → defaults', () {
    File('${dir.path}/settings.json').writeAsStringSync('not json');
    final s = loadSettings(dir);
    expect(s.broker, 'broker.hivemq.com');
    expect(s.port, 1883);
    expect(s.clientId, matches(RegExp(r'^climanet-app-[0-9a-f]{4}$')));
  });

  test('002 FR-1.b save then load round-trips', () {
    saveSettings(dir, const Settings(broker: 'b.example.com', port: 1884, clientId: 'x'));
    final s = loadSettings(dir);
    expect(s.broker, 'b.example.com');
    expect(s.port, 1884);
    expect(s.clientId, 'x');
  });
}

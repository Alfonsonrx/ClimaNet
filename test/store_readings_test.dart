import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';

void main() {
  late DateTime now;
  late ClimaStore store;

  setUp(() {
    now = DateTime(2026, 1, 1, 21, 33, 5);
    store = ClimaStore(
      publish: (t, p, r) {},
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      clock: () => now,
    )..registerReadings();
  });

  test('003 FR-1.a temperatura decimal payload becomes temp, spaces accepted', () {
    store.onMessage('climanet/temperatura', '24.6');
    expect(store.temp, 24.6);
    store.onMessage('climanet/temperatura', ' 25.1 ');
    expect(store.temp, 25.1);
  });

  test('003 FR-1.a registers temperatura, humedad, distancia as SUB in order', () {
    expect(
      [for (final t in store.topics) (t.name, t.dir)],
      [
        ('climanet/temperatura', TopicDir.sub),
        ('climanet/humedad', TopicDir.sub),
        ('climanet/distancia', TopicDir.sub),
      ],
    );
  });

  test('003 FR-1.a lastHour keeps temperatures of the last 60 minutes only', () {
    final t0 = now;
    now = t0.subtract(const Duration(minutes: 61));
    store.onMessage('climanet/temperatura', '20');
    now = t0.subtract(const Duration(minutes: 30));
    store.onMessage('climanet/temperatura', '21');
    now = t0;
    store.onMessage('climanet/temperatura', '22');
    expect(store.lastHour, [
      (t0.subtract(const Duration(minutes: 30)), 21.0),
      (t0, 22.0),
    ]);
  });

  test('003 FR-1.b humedad decimal payload becomes hum', () {
    store.onMessage('climanet/humedad', '75.8');
    expect(store.hum, 75.8);
  });

  test('003 FR-1.c distancia is rounded to a whole number', () {
    store.onMessage('climanet/distancia', '31.6');
    expect(store.dist, 32);
    store.onMessage('climanet/distancia', '31.4');
    expect(store.dist, 31);
  });

  test('003 FR-1.d non-numeric payload keeps the previous value', () {
    store.onMessage('climanet/temperatura', '24.6');
    store.onMessage('climanet/humedad', '75.8');
    store.onMessage('climanet/distancia', '31');
    for (final bad in ['hot', '24,6', 'NaN', 'Infinity', '-Infinity', '']) {
      store.onMessage('climanet/temperatura', bad);
      store.onMessage('climanet/humedad', bad);
      store.onMessage('climanet/distancia', bad);
      expect(store.temp, 24.6, reason: bad);
      expect(store.hum, 75.8, reason: bad);
      expect(store.dist, 31, reason: bad);
    }
    expect(store.lastHour, hasLength(1));
  });

  test('003 FR-1.f disconnecting keeps the last readings', () {
    store.onConnecting();
    store.onConnected();
    store.onMessage('climanet/temperatura', '24.6');
    store.onMessage('climanet/humedad', '75.8');
    store.onMessage('climanet/distancia', '31');
    store.onDisconnected();
    expect((store.temp, store.hum, store.dist), (24.6, 75.8, 31));
  });

  test('003 FR-1.h any message records its arrival time', () {
    expect(store.lastMessageAt, isNull);
    store.onMessage('other/topic', 'x');
    expect(store.lastMessageAt, DateTime(2026, 1, 1, 21, 33, 5));
    now = DateTime(2026, 1, 1, 21, 34);
    store.onMessage('climanet/temperatura', 'hot');
    expect(store.lastMessageAt, now);
  });
}

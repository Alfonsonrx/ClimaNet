import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/format.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';

void main() {
  late List<(String, String, bool)> published;
  late List<Settings> connects;
  late List<Settings> saves;
  late int disconnects;
  late List<(String, DateTime)> handled;
  late DateTime now;
  late ClimaStore store;

  setUp(() {
    published = [];
    connects = [];
    saves = [];
    disconnects = 0;
    handled = [];
    now = DateTime(2026, 1, 1, 21, 12);
    store = ClimaStore(
      publish: (t, p, r) => published.add((t, p, r)),
      connect: connects.add,
      disconnect: () => disconnects++,
      saveSettings: saves.add,
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      clock: () => now,
    )
      ..register(TopicDef('t/sub', TopicDir.sub,
          handler: (p, n) => handled.add((p, n))))
      ..register(const TopicDef('t/pub', TopicDir.pub, retain: true));
  });

  test('002 FR-1.b connectWith saves and connects with exactly the fields', () {
    final r = store.connectWith('b.example.com', '1884', 'x');
    expect(r, (brokerError: null, portError: null));
    for (final list in [saves, connects]) {
      expect(list, hasLength(1));
      expect(list.single.broker, 'b.example.com');
      expect(list.single.port, 1884);
      expect(list.single.clientId, 'x');
    }
    expect(store.settings, same(saves.single));
  });

  test('002 FR-1.c port abc or 70000 → Puerto inválido, no connect', () {
    for (final bad in ['abc', '70000', '0', '', '18.5']) {
      final r = store.connectWith('b', bad, 'x');
      expect(r.portError, 'Puerto inválido', reason: bad);
      expect(r.brokerError, isNull);
    }
    expect(connects, isEmpty);
    expect(saves, isEmpty);
    expect(store.connectWith('b', ' 1883 ', 'x').portError, isNull);
    expect(connects.single.port, 1883);
  });

  test('002 FR-1.d empty broker → Ingresa un broker, no connect', () {
    final r = store.connectWith('  ', '1883', 'x');
    expect(r.brokerError, 'Ingresa un broker');
    expect(r.portError, isNull);
    expect(connects, isEmpty);
    expect(saves, isEmpty);
    final both = store.connectWith('', 'abc', 'x');
    expect(both, (brokerError: 'Ingresa un broker', portError: 'Puerto inválido'));
  });

  test('002 FR-1.g connected: settings change only at the next connectWith', () {
    store.onConnected();
    final before = store.settings;
    store.connectWith('', 'abc', 'x');
    expect(store.settings, same(before));
    expect(connects, isEmpty);
    store.connectWith('other', '1885', 'y');
    expect(store.settings.broker, 'other');
    expect(connects, hasLength(1));
  });

  test('002 FR-1.f disconnectNow calls disconnect and resets state', () {
    store.onConnected();
    store.onLatency(42);
    store.disconnectNow();
    expect(disconnects, 1);
    expect(store.conn, ConnState.disconnected);
    expect(store.latencyMs, isNull);
  });

  test('002 FR-2.c onConnecting → connecting', () {
    store.onConnecting();
    expect(store.conn, ConnState.connecting);
  });

  test('002 FR-2.e msgCount counts messages, resets on a new connection', () {
    store.onConnected();
    for (var i = 0; i < 1204; i++) {
      store.onMessage('t/sub', '$i');
    }
    expect(store.msgCount, 1204);
    store.onDisconnected();
    store.onConnected();
    expect(store.msgCount, 0);
  });

  test('002 FR-2.f connectedAt is the clock when the connection opened', () {
    store.onConnected();
    expect(store.connectedAt, DateTime(2026, 1, 1, 21, 12));
  });

  test('002 FR-2.g failure shows broker:port, cleared by onConnecting', () {
    store.onConnecting();
    store.onDisconnected('refused');
    expect(store.conn, ConnState.disconnected);
    expect(store.connError, 'No se pudo conectar a b.example.com:1883');
    store.onConnecting();
    expect(store.connError, isNull);
  });

  test('002 FR-3.b connected: value is last received on SUB, last published on PUB', () {
    store.onConnected();
    store.onMessage('t/sub', 'x');
    store.publishFor('t/pub', 'y');
    expect(store.topicValue('t/sub'), 'x');
    expect(store.topicValue('t/pub'), 'y');
  });

  test('002 FR-3.c disconnected: every topic value is —', () {
    store.onConnected();
    store.onMessage('t/sub', 'x');
    store.publishFor('t/pub', 'y');
    store.onDisconnected();
    expect(store.topicValue('t/sub'), dash);
    expect(store.topicValue('t/pub'), dash);
    store.onConnected();
    expect(store.topicValue('t/sub'), 'x');
  });

  test('002 FR-3.d connected, no payload yet → —', () {
    store.onConnected();
    expect(store.topicValue('t/sub'), dash);
  });

  test('002 FR-4.b publishes with the declared retain flag, only while connected', () {
    store.publishFor('t/pub', 'n');
    expect(published, isEmpty);
    expect(store.lastPayload, isEmpty);
    store.onConnected();
    store.publishFor('t/pub', 'y');
    expect(published, [('t/pub', 'y', true)]);
  });

  test('002 FR-4.c message on a subscribed topic reaches its handler as text with the time', () {
    store.onConnected();
    store.onMessage('t/sub', 'x');
    expect(handled, [('x', DateTime(2026, 1, 1, 21, 12))]);
  });

  test('002 every state change notifies listeners', () {
    var n = 0;
    store.addListener(() => n++);
    store.onConnecting();
    store.onConnected();
    store.onMessage('t/sub', 'x');
    store.publishFor('t/pub', 'y');
    store.onLatency(5);
    store.disconnectNow();
    store.onDisconnected('e');
    expect(n, 7);
  });
}

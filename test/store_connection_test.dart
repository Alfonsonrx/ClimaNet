import 'package:flutter_test/flutter_test.dart';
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

  List<(LogKind, String, String)> lines() =>
      [for (final l in store.log) (l.kind, l.text, l.value)];

  test('002 FR-5.a connect attempt logs "\$ mqtt connect b:p"', () {
    store.onConnecting();
    expect(lines().lastOrNull, (LogKind.cmd, 'mqtt connect b.example.com:1883', ''));
  });

  test('002 FR-5.b connection open logs "OK CONNACK id=<client ID>"', () {
    store.settings = const Settings(broker: 'b', port: 1, clientId: 'x');
    store.onConnected();
    expect(lines().lastOrNull, (LogKind.ok, 'CONNACK id=x', ''));
  });

  test('002 FR-5.c subscribe logs "\$ mqtt sub <topic>"', () {
    var n = 0;
    store.addListener(() => n++);
    store.onSubscribed('t/sub');
    expect(lines().lastOrNull, (LogKind.cmd, 'mqtt sub t/sub', ''));
    expect(n, 1);
  });

  test('002 FR-5.d message logs "← topic payload" with the clock time', () {
    store.onMessage('t/sub', 'x');
    expect(lines().lastOrNull, (LogKind.rx, 't/sub', 'x'));
    expect(store.log.last.time, now);
    store.onMessage('other', 'z');
    expect(lines().lastOrNull, (LogKind.rx, 'other', 'z'));
  });

  test('002 FR-5.e publish logs "→ topic payload" only when it publishes', () {
    store.publishFor('t/pub', 'n');
    expect(store.log, isEmpty);
    store.onConnected();
    final before = store.log.length;
    store.publishFor('t/pub', 'y');
    expect(lines().lastOrNull, (LogKind.tx, 't/pub', 'y'));
    expect(store.log.last.time, now);
    store.publishFor('nope', 'y');
    expect(store.log, hasLength(before + 1));
  });

  test('002 FR-5.f Desconectar logs "\$ mqtt disconnect" then the close', () {
    store.onConnected();
    store.disconnectNow();
    expect(lines().skip(1), [
      (LogKind.cmd, 'mqtt disconnect', ''),
      (LogKind.err, 'conexión cerrada', ''),
    ]);
    store.disconnectNow();
    expect(lines().skip(3), [(LogKind.cmd, 'mqtt disconnect', '')]);
  });

  test('002 FR-5.g open connection closing logs "-- conexión cerrada"', () {
    store.onConnected();
    store.onDisconnected();
    expect(lines().lastOrNull, (LogKind.err, 'conexión cerrada', ''));
    final n = store.log.length;
    store.onDisconnected();
    expect(store.log, hasLength(n));
  });

  test('002 FR-5.h failed attempt logs "-- no se pudo conectar"', () {
    store.onConnecting();
    store.onDisconnected('refused');
    expect(lines().lastOrNull, (LogKind.err, 'no se pudo conectar', ''));
    expect(store.log, hasLength(2));
  });

  test('002 FR-5.j keeps the newest 50 lines', () {
    for (var i = 1; i <= 60; i++) {
      store.onMessage('t/sub', '$i');
    }
    expect(store.log, hasLength(50));
    expect(lines().first, (LogKind.rx, 't/sub', '11'));
    expect(lines().last, (LogKind.rx, 't/sub', '60'));
  });

  test('002 FR-1.b connectWith saves and connects with exactly the fields', () {
    final r = store.connectWith('b.example.com', '1884', 'x');
    expect(r, (brokerError: null, portError: null, pathError: null, transportError: null));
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
    expect(both, (brokerError: 'Ingresa un broker', portError: 'Puerto inválido', pathError: null, transportError: null));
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

  test('002 FR-2.k onConnecting → connecting', () {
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

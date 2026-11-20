import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Settings> connects;
  late List<Settings> saves;
  late DateTime now;

  ClimaStore make({bool https = false, Settings? settings}) => ClimaStore(
        publish: (_, _, _) {},
        connect: connects.add,
        disconnect: () {},
        saveSettings: saves.add,
        settings: settings ??
            const Settings(
                broker: 'b.example.com', port: 8084, clientId: 'c', transport: Transport.wss),
        clock: () => now,
        web: true,
        https: https,
      )..register(const TopicDef('t/sub', TopicDir.sub));

  setUp(() {
    connects = [];
    saves = [];
    now = DateTime(2026, 11, 20, 21, 12);
  });

  String last(ClimaStore s) => s.log.last.text;

  test('008 FR-2.f WS/WSS with a ruta lacking "/" or holding a space → Ruta inválida, no connect', () {
    final s = make();
    for (final bad in ['mqtt', '/a b', '']) {
      final r = s.connectWith('b.example.com', '8084', 'c', transport: Transport.wss, path: bad);
      expect(r.pathError, 'Ruta inválida', reason: bad);
    }
    expect(s.connectWith('b.example.com', '8083', 'c', transport: Transport.ws, path: 'mqtt').pathError,
        'Ruta inválida');
    expect(connects, isEmpty);
    expect(saves, isEmpty);
    expect(s.connectWith('b.example.com', '1883', 'c', transport: Transport.tcp, path: 'mqtt').pathError, isNull);
    expect(connects, hasLength(1));
    expect(s.connectWith('b.example.com', '8084', 'c', transport: Transport.wss, path: '/').pathError, isNull);
    expect(connects, hasLength(2));
  });

  test('008 FR-2.g https page + WS → "Página https: usa WSS", no connect; http page connects', () {
    final s = make(https: true);
    final r = s.connectWith('b.example.com', '8083', 'c', transport: Transport.ws, path: '/mqtt');
    expect(r.transportError, 'Página https: usa WSS');
    expect(connects, isEmpty);
    expect(s.connectWith('b.example.com', '8084', 'c', transport: Transport.wss, path: '/mqtt').transportError,
        isNull);
    expect(connects, hasLength(1));
    final plain = make();
    expect(plain.connectWith('b.example.com', '8083', 'c', transport: Transport.ws, path: '/mqtt').transportError,
        isNull);
    expect(connects, hasLength(2));
  });

  test('008 FR-2.h connect line names the ws/wss URL; TCP keeps broker:port', () {
    final s = make()..onConnecting();
    expect(last(s), 'mqtt connect wss://b.example.com:8084/mqtt');
    final t = make(settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'))..onConnecting();
    expect(last(t), 'mqtt connect b.example.com:1883');
  });

  test('008 FR-2.i failure text names the ws/wss URL', () {
    final s = make()
      ..onConnecting()
      ..onDisconnected('refused');
    expect(s.connError, 'No se pudo conectar a wss://b.example.com:8084/mqtt');
  });

  test('008 FR-2.j over WSS: latency, message count and since as over TCP', () {
    final s = make()
      ..onConnecting()
      ..onConnected();
    for (var i = 0; i < 3; i++) {
      s.onMessage('t/sub', '$i');
    }
    s.onLatency(40);
    expect((s.msgCount, s.latencyMs, s.connectedAt), (3, 40, now));
  });

  test('008 FR-3.d Conectar saves the transport and ruta shown', () {
    final s = make();
    s.connectWith('b.example.com', '8083', 'c', transport: Transport.ws, path: '/ws');
    expect((saves.single.transport, saves.single.path), (Transport.ws, '/ws'));
    expect(connects.single, same(saves.single));
  });

  test('008 FR-3.e connected: a changed transport applies only at the next Conectar', () {
    final s = make()
      ..onConnecting()
      ..onConnected();
    final before = s.settings;
    // The fields changed on screen: nothing reaches the store until connectWith.
    expect(connects, isEmpty);
    expect(s.conn, ConnState.connected);
    expect(s.settings, same(before));
    s.connectWith('b.example.com', '8083', 'c', transport: Transport.ws, path: '/mqtt');
    expect(s.settings.transport, Transport.ws);
    expect(connects, hasLength(1));
  });

  test('008 FR-3.h a style pick keeps the transport and ruta', () {
    final s = make(settings: const Settings(
        broker: 'b.example.com', port: 8084, clientId: 'c', transport: Transport.wss, path: '/ws'));
    s.setStyle(AppStyle.original);
    expect((saves.single.transport, saves.single.path, saves.single.style), (Transport.wss, '/ws', AppStyle.original));
  });

  test('008 FR-4.c a refused save logs "-- no se pudo guardar" once per page load', () {
    final s = make()
      ..onSaveFailed()
      ..onSaveFailed();
    final lines = [for (final l in s.log) if (l.text == 'no se pudo guardar') l.kind];
    expect(lines, [LogKind.err]);
  });

  test('008 FR-4.d a refused save still connects with the new settings, kept in memory', () {
    final s = ClimaStore(
      publish: (_, _, _) {},
      connect: connects.add,
      disconnect: () {},
      saveSettings: (_) => false,
      settings: const Settings(broker: 'b.example.com', port: 8084, clientId: 'c', transport: Transport.wss),
      web: true,
    );
    s.connectWith('x.example.com', '8083', 'c', transport: Transport.ws, path: '/ws');
    expect((connects.single.broker, s.settings.broker, s.settings.transport), ('x.example.com', 'x.example.com', Transport.ws));
  });
}

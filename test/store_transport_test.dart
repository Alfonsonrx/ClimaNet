import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Settings> connects;
  late List<Settings> saves;
  late DateTime now;

  ClimaStore make({bool web = true, Settings? settings}) => ClimaStore(
        publish: (_, _, _) {},
        connect: connects.add,
        disconnect: () {},
        saveSettings: saves.add,
        settings: settings ?? const Settings(broker: 'b.example.com', port: 8084, clientId: 'c'),
        clock: () => now,
        web: web,
      )..register(const TopicDef('t/sub', TopicDir.sub));

  setUp(() {
    connects = [];
    saves = [];
    now = DateTime(2026, 11, 20, 21, 12);
  });

  String last(ClimaStore s) => s.log.last.text;

  test('008 FR-2.h browser: connect line names the wss URL; installed keeps broker:port', () {
    final s = make()..onConnecting();
    expect(last(s), 'mqtt connect wss://b.example.com:8084/mqtt');
    final t = make(web: false, settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'))
      ..onConnecting();
    expect(last(t), 'mqtt connect b.example.com:1883');
  });

  test('008 FR-2.i failure text names the wss URL', () {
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
      settings: const Settings(broker: 'b.example.com', port: 8084, clientId: 'c'),
      web: true,
    );
    s.connectWith('x.example.com', '8443', 'c');
    expect((connects.single.broker, s.settings.broker, s.settings.port), ('x.example.com', 'x.example.com', 8443));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';

void main() {
  late DateTime now;
  late List<(String, String, bool)> published;
  late ClimaStore store;

  setUp(() {
    now = DateTime(2026, 1, 1, 21, 32, 47);
    published = [];
    store = ClimaStore(
      publish: (t, p, r) => published.add((t, p, r)),
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      clock: () => now,
    )
      ..registerReadings()
      ..registerGate()
      ..onConnected();
  });

  test('004 FR-1.a estado abierta/cerrada in any case becomes the gate state', () {
    expect(store.gateOpen, isNull);
    store.onMessage('climanet/estado', 'ABIERTA');
    expect(store.gateOpen, true);
    store.onMessage('climanet/estado', ' Cerrada ');
    expect(store.gateOpen, false);
  });

  test('004 FR-1.a gate topics registered after the readings, modo and umbral subscribed', () {
    expect(store.subscribedNames, [
      'climanet/temperatura',
      'climanet/humedad',
      'climanet/distancia',
      'climanet/estado',
      'climanet/angulo',
      'climanet/compuerta/modo',
      'climanet/compuerta/umbral',
    ]);
  });

  test('004 FR-1.j firmware Abierto/Cerrado in any case become the gate state', () {
    store.onMessage('climanet/estado', 'Abierto');
    expect(store.gateOpen, true);
    store.onMessage('climanet/estado', 'Cerrado');
    expect(store.gateOpen, false);
    store.onMessage('climanet/estado', ' ABIERTO ');
    expect(store.gateOpen, true);
  });

  test('004 FR-1.j a firmware state change records an event', () {
    store.onMessage('climanet/estado', 'Cerrado');
    store.onMessage('climanet/estado', 'Abierto');
    expect(store.events.single.action, 'ABRE');
  });

  test('004 FR-1.b any other gate-state payload keeps the previous state', () {
    store.onMessage('climanet/estado', 'cerrada');
    for (final bad in ['half', '', 'abrir', '1']) {
      store.onMessage('climanet/estado', bad);
      expect(store.gateOpen, false, reason: bad);
    }
  });

  test('004 FR-1.e decimal angle is rounded to a whole number', () {
    store.onMessage('climanet/angulo', '87.6');
    expect(store.angle, 88);
  });

  test('004 FR-1.f non-numeric angle keeps the previous angle', () {
    store.onMessage('climanet/angulo', '90');
    for (final bad in ['x', '', 'NaN', '9O']) {
      store.onMessage('climanet/angulo', bad);
      expect(store.angle, 90, reason: bad);
    }
  });

  test('004 FR-2.i fresh store is in AUTO', () {
    expect(store.mode, GateMode.auto);
  });

  test('004 FR-2.b selecting a mode publishes it retained to modo', () {
    store.selectMode(GateMode.manual);
    expect(published, [('climanet/compuerta/modo', 'manual', true)]);
    expect(store.mode, GateMode.manual);
    store.selectMode(GateMode.auto);
    expect(published.last, ('climanet/compuerta/modo', 'auto', true));
  });

  test('004 FR-2.b mode follows a renamed topic set', () {
    store.applyTopics(store.topicSet.withPrefix('e2/'));
    store.selectMode(GateMode.manual);
    expect(published.last, ('e2/compuerta/modo', 'manual', true));
  });

  test('004 FR-2.c auto/manual on modo selects that mode', () {
    store.onMessage('climanet/compuerta/modo', 'manual');
    expect(store.mode, GateMode.manual);
    store.onMessage('climanet/compuerta/modo', 'other');
    expect(store.mode, GateMode.manual);
    store.onMessage('climanet/compuerta/modo', 'auto');
    expect(store.mode, GateMode.auto);
  });

  test('004 FR-3.a action publishes abrir (closed or unknown) or cerrar (open), not retained', () {
    store.toggleGate();
    store.onMessage('climanet/estado', 'cerrada');
    store.toggleGate();
    store.onMessage('climanet/estado', 'abierta');
    store.toggleGate();
    expect(published, [
      ('climanet/compuerta/set', 'abrir', false),
      ('climanet/compuerta/set', 'abrir', false),
      ('climanet/compuerta/set', 'cerrar', false),
    ]);
  });

  test('004 FR-3.b a command does not change the gate state; a state message does', () {
    store.onMessage('climanet/estado', 'cerrada');
    store.toggleGate();
    expect(store.gateOpen, false);
    store.onMessage('climanet/estado', 'abierta');
    expect(store.gateOpen, true);
  });

  // testWidgets for its fake clock: the 5 s wait runs on a real Timer (spec D13)
  testWidgets('004 FR-3.c no matching state 5 s after a command → noResponse', (tester) async {
    store.onMessage('climanet/estado', 'Cerrado');
    store.toggleGate(); // abrir
    await tester.pump(const Duration(milliseconds: 4900));
    expect(store.noResponse, false);
    store.onMessage('climanet/estado', 'Cerrado'); // not the commanded state
    await tester.pump(const Duration(milliseconds: 100));
    expect(store.noResponse, true);
  });

  testWidgets('004 FR-3.d the commanded state clears noResponse, also when late', (tester) async {
    store.onMessage('climanet/estado', 'Cerrado');
    store.toggleGate();
    await tester.pump(const Duration(seconds: 2));
    store.onMessage('climanet/estado', 'Abierto');
    await tester.pump(const Duration(seconds: 5));
    expect(store.noResponse, false);
    store.toggleGate(); // cerrar
    await tester.pump(const Duration(seconds: 6));
    expect(store.noResponse, true);
    store.onMessage('climanet/estado', 'cerrada');
    expect(store.noResponse, false);
  });

  testWidgets('004 FR-3.d another command clears noResponse and waits again', (tester) async {
    store.toggleGate();
    await tester.pump(const Duration(seconds: 5));
    expect(store.noResponse, true);
    store.toggleGate();
    expect(store.noResponse, false);
    await tester.pump(const Duration(seconds: 5));
    expect(store.noResponse, true);
  });

  test('004 FR-4.b setThreshold publishes the whole number retained to umbral', () {
    store.setThreshold(33);
    expect(store.threshold, 33);
    expect(published, [('climanet/compuerta/umbral', '33', true)]);
  });

  test('004 FR-4.c whole number 5–60 on umbral becomes the threshold', () {
    store.onMessage('climanet/compuerta/umbral', '33');
    expect(store.threshold, 33);
    store.onMessage('climanet/compuerta/umbral', '5');
    expect(store.threshold, 5);
    store.onMessage('climanet/compuerta/umbral', '60');
    expect(store.threshold, 60);
  });

  test('004 FR-4.d anything else on umbral keeps the threshold', () {
    for (final bad in ['4', '61', '3.5', '20.0', 'x', '', '80']) {
      store.onMessage('climanet/compuerta/umbral', bad);
      expect(store.threshold, 20, reason: bad);
    }
  });

  test('004 FR-4.f nudge ±1 within 5–60 and publish; no publish at the edge', () {
    store.nudgeThreshold(1);
    expect(store.threshold, 21);
    expect(published, [('climanet/compuerta/umbral', '21', true)]);
    published.clear();
    store.onMessage('climanet/compuerta/umbral', '5');
    store.nudgeThreshold(-1);
    expect(store.threshold, 5);
    store.onMessage('climanet/compuerta/umbral', '60');
    store.nudgeThreshold(1);
    expect(store.threshold, 60);
    expect(published, isEmpty);
  });

  test('004 FR-5.f a state change records time HH:MM:SS and ABRE/CIERRA; first state does not', () {
    store.onMessage('climanet/estado', 'cerrada');
    expect(store.events, isEmpty);
    store.onMessage('climanet/estado', 'abierta');
    now = DateTime(2026, 1, 1, 21, 40, 3);
    store.onMessage('climanet/estado', 'abierta');
    store.onMessage('climanet/estado', 'cerrada');
    expect([for (final e in store.events) (e.time, e.action)], [
      ('21:40:03', 'CIERRA'),
      ('21:32:47', 'ABRE'),
    ]);
  });

  test('004 FR-5.f events are capped at 20, newest kept', () {
    store.onMessage('climanet/estado', 'cerrada');
    for (var i = 0; i < 25; i++) {
      store.onMessage('climanet/estado', i.isEven ? 'abierta' : 'cerrada');
    }
    expect(store.events, hasLength(20));
    expect(store.events.first.open, true);
  });

  test('004 FR-5.f openings call the onGateOpened hooks with the time', () {
    final opened = <DateTime>[];
    store.onGateOpened.add(opened.add);
    store.onMessage('climanet/estado', 'abierta');
    store.onMessage('climanet/estado', 'cerrada');
    store.onMessage('climanet/estado', 'abierta');
    expect(opened, [now]);
  });

  test('004 FR-5.g AUTO event: source auto, detail dist=<d>cm or dist=--cm', () {
    store.onMessage('climanet/estado', 'cerrada');
    store.onMessage('climanet/estado', 'abierta');
    store.onMessage('climanet/distancia', '14');
    store.onMessage('climanet/estado', 'cerrada');
    expect([for (final e in store.events) (e.src, e.detail)], [
      ('auto', 'dist=14cm'),
      ('auto', 'dist=--cm'),
    ]);
  });

  test('004 FR-5.h MANUAL event: source manual, detail pub compuerta/set', () {
    store.onMessage('climanet/compuerta/modo', 'manual');
    store.onMessage('climanet/estado', 'cerrada');
    store.onMessage('climanet/estado', 'abierta');
    expect((store.events.single.src, store.events.single.detail), ('manual', 'pub compuerta/set'));
  });
}

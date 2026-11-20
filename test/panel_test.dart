import 'package:climanet/persist.dart';
import 'package:climanet/readings.dart';
import 'package:climanet/screens/panel.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late List<int> calls;
  late ClimaStore store;

  setUp(() {
    now = DateTime(2026, 11, 20, 21, 33, 5);
    calls = [];
    store = ClimaStore(
      publish: (t, p, r) {},
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      clock: () => now,
    )
      ..registerReadings()
      ..register(const TopicDef('t/pub', TopicDir.pub));
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      home: Scaffold(body: PanelScreen(store: store, goTo: calls.add)),
    ));
  }

  Future<void> done(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  // A Text (plain or rich) whose text starts and ends with the given strings.
  Finder valueText(String start, String end) => find.byWidgetPredicate((w) {
        if (w is! Text) return false;
        final s = w.data ?? w.textSpan?.toPlainText() ?? '';
        return s.startsWith(start) && s.endsWith(end);
      });

  Finder rich(String s) => find.textContaining(s, findRichText: true);

  final sparkChars = find.byWidgetPredicate(
    (w) => w is Text && RegExp('[▁-▇]').hasMatch(w.data ?? ''),
  );

  testWidgets('003 FR-2.d comment above the PANEL_EN_VIVO title', (tester) async {
    await pump(tester);
    expect(find.text('// estación meteorológica iot'), findsOneWidget);
    expect(find.text('PANEL_EN_VIVO'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('// estación meteorológica iot')).dy,
      lessThan(tester.getTopLeft(find.text('PANEL_EN_VIVO')).dy),
    );
    await done(tester);
  });

  testWidgets('003 FR-1.j 003 FR-1.k fresh start shows rx --:--:-- and -- readings', (tester) async {
    await pump(tester);
    expect(rich('rx --:--:--'), findsOneWidget);
    expect(valueText('--', '°C'), findsOneWidget);
    expect(valueText('--', '%'), findsOneWidget);
    expect(valueText('--', 'cm'), findsOneWidget);
    await done(tester);
  });

  testWidgets('003 FR-1.h 003 FR-1.i rx time and message count under the title', (tester) async {
    for (var i = 0; i < 1204; i++) {
      store.onMessage('other/topic', 'x');
    }
    store.onMessage('other/topic', 'x');
    await pump(tester);
    expect(find.text('rx 21:33:05 · msg #1.205'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('PANEL_EN_VIVO')).dy,
      lessThan(tester.getTopLeft(find.text('rx 21:33:05 · msg #1.205')).dy),
    );
    await done(tester);
  });

  testWidgets('003 FR-3.a temperature with one decimal followed by °C', (tester) async {
    store.onMessage('climanet/temperatura', '24.6');
    await pump(tester);
    expect(valueText('24.6', '°C'), findsOneWidget);
    await done(tester);
  });

  testWidgets('003 FR-3.e 003 FR-3.j no line with fewer than 2 temperatures, captions with 2', (tester) async {
    store.onMessage('climanet/temperatura', '24.6');
    await pump(tester);
    expect(find.text('-60m'), findsNothing);
    expect(sparkChars, findsNothing);

    now = now.add(const Duration(minutes: 1));
    store.onMessage('climanet/temperatura', '25.0');
    await tester.pump();
    expect(find.text(sparkline(store.lastHour, now)), findsOneWidget);
    expect(sparkChars, findsOneWidget);
    for (final c in ['-60m', '-30m', 'ahora']) {
      expect(find.text(c), findsOneWidget);
    }
    await done(tester);
  });

  testWidgets('003 FR-3.g 003 FR-3.h mín, máx and signed delta of the last hour', (tester) async {
    now = now.subtract(const Duration(minutes: 30));
    store.onMessage('climanet/temperatura', '23.0');
    now = now.add(const Duration(minutes: 30));
    store.onMessage('climanet/temperatura', '24.6');
    await pump(tester);
    expect(find.text('mín 23.0'), findsOneWidget);
    expect(find.text('máx 24.6'), findsOneWidget);
    expect(find.text('Δ +1.6'), findsOneWidget);
    await done(tester);
  });

  testWidgets('003 FR-4.a 003 FR-4.d humidity value, bar and label', (tester) async {
    store.onMessage('climanet/humedad', '75.8');
    await pump(tester);
    expect(valueText('75.8', '%'), findsOneWidget);
    expect(find.text('[███████████░░░]'), findsOneWidget);
    expect(find.text('> húmedo'), findsOneWidget);
    await done(tester);
  });

  testWidgets('003 FR-5.a 003 FR-5.e 003 FR-5.g close object: whole cm, track and red bold label', (tester) async {
    store.onMessage('climanet/distancia', '19');
    await pump(tester);
    expect(valueText('19', 'cm'), findsOneWidget);
    expect(find.text(distTrack(19, 20)), findsOneWidget);
    final label = tester.widget<Text>(find.text('! OBJETO CERCA'));
    expect(label.style?.color, C.red);
    expect(label.style?.fontWeight, FontWeight.w700);
    await done(tester);
  });

  testWidgets('003 FR-5.g clear distance shows > despejado', (tester) async {
    store.onMessage('climanet/distancia', '32');
    await pump(tester);
    expect(find.text('> despejado'), findsOneWidget);
    expect(find.text('! OBJETO CERCA'), findsNothing);
    expect(find.text(distTrack(32, 20)), findsOneWidget);
    await done(tester);
  });

  testWidgets('003 FR-1.f readings stay after disconnecting', (tester) async {
    await pump(tester);
    store.onMessage('climanet/temperatura', '24.6');
    store.onMessage('climanet/humedad', '75.8');
    store.onMessage('climanet/distancia', '31');
    store.onConnecting();
    store.onConnected();
    store.onDisconnected();
    await tester.pump();
    expect(valueText('24.6', '°C'), findsOneWidget);
    expect(valueText('75.8', '%'), findsOneWidget);
    expect(valueText('31', 'cm'), findsOneWidget);
    await done(tester);
  });

  testWidgets('003 FR-6.a RX_LOG shows the 3 newest rx messages, newest first', (tester) async {
    store.onConnecting();
    store.onConnected();
    void rx(String topic, String payload) {
      store.onMessage(topic, payload);
      now = now.add(const Duration(seconds: 1));
    }

    rx('climanet/humedad', '70.1');
    rx('climanet/distancia', '31');
    store.publishFor('t/pub', '1');
    rx('climanet/temperatura', '26.3');
    rx('climanet/humedad', '75.9');
    await pump(tester);

    expect(find.text('[05] RX_LOG'), findsOneWidget);
    expect(find.text('←'), findsNWidgets(3));
    expect(find.text('70.1'), findsNothing);
    expect(find.text('21:33:05'), findsNothing);
    expect(find.text('climanet/humedad'), findsOneWidget);
    final ys = [
      for (final p in ['75.9', '26.3', '31']) tester.getTopLeft(find.text(p)).dy,
    ];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(ys.toSet(), hasLength(3));
    await done(tester);
  });

  testWidgets('003 FR-6.b no messages shows -- sin mensajes', (tester) async {
    await pump(tester);
    expect(find.text('-- sin mensajes'), findsOneWidget);
    expect(find.text('←'), findsNothing);
    await done(tester);
  });

  testWidgets('003 gateBox slot is shown between the readings and RX_LOG', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      home: Scaffold(body: PanelScreen(store: store, goTo: calls.add, gateBox: const Text('GATE'))),
    ));
    expect(
      tester.getTopLeft(find.text('GATE')).dy,
      lessThan(tester.getTopLeft(find.text('[05] RX_LOG')).dy),
    );
    await done(tester);
  });

  testWidgets('001 FR-3.c panel meets the iOS tap target guideline', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
    await done(tester);
  });
}

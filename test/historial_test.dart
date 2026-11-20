import 'package:climanet/history.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/screens/historial.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 18, 14, 20, 30); // a Wednesday
  late History history;
  late ClimaStore store;

  setUp(() {
    history = History();
    store = ClimaStore(
      publish: (_, _, _) {},
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      clock: () => now,
      history: history,
    );
  });

  // a reading every 10 minutes over the last 7 days, rising with time
  void fill() {
    for (var k = 0; k < 7 * 24 * 6; k++) {
      final t = now.subtract(Duration(minutes: 10 * k));
      history.add(t, temp: 23 - k / 1008, hum: 74 - k / 168, counted: true);
    }
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      home: Scaffold(body: HistorialScreen(store: store)),
    ));
  }

  Future<void> done(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  Finder rich(String s) => find.textContaining(s, findRichText: true);

  testWidgets('005 FR-2.i 24H selected when the tab first opens', (tester) async {
    await pump(tester);
    expect(find.text('HISTORIAL'), findsOneWidget);
    final seg = tester.widget<Segmented<HistRange>>(find.byType(Segmented<HistRange>));
    expect(seg.selected, HistRange.h24);
    await done(tester);
  });

  testWidgets('005 FR-2.j selected range bracketed', (tester) async {
    await pump(tester);
    expect(find.text('[24H]'), findsOneWidget);
    expect(find.text('1H'), findsOneWidget);
    expect(find.text('7D'), findsOneWidget);
    await tester.tap(find.text('1H'));
    await tester.pump();
    expect(find.text('[1H]'), findsOneWidget);
    expect(find.text('24H'), findsOneWidget);
    await done(tester);
  });

  testWidgets('005 FR-2.k charts drawn from the range, labelled for screen readers', (tester) async {
    fill();
    await pump(tester);
    final q = history.query(HistRange.h24, now);
    expect(find.text(textChart(q.temp, 1)!.join('\n')), findsOneWidget);
    expect(find.text(textChart(q.hum, 0)!.join('\n')), findsOneWidget);
    expect(find.bySemanticsLabel('Gráfico de temperatura'), findsOneWidget);
    expect(find.bySemanticsLabel('Gráfico de humedad'), findsOneWidget);
    await tester.tap(find.text('7D'));
    await tester.pump();
    expect(find.text(textChart(history.query(HistRange.d7, now).temp, 1)!.join('\n')), findsOneWidget);
    await done(tester);
  });

  testWidgets('005 FR-2.l axis labels follow the range', (tester) async {
    fill();
    await pump(tester);
    expect(find.text(axisLines(['14h', '20h', '02h', '08h', 'ahora']).join('\n')), findsNWidgets(2));
    await tester.tap(find.text('7D'));
    await tester.pump();
    expect(find.text(axisLines(['ju', 'vi', 'sa', 'do', 'lu', 'ma', 'mi']).join('\n')), findsNWidgets(2));
    await done(tester);
  });

  testWidgets('005 FR-2.n RESUMEN table with the range stats', (tester) async {
    fill();
    await pump(tester);
    final q = history.query(HistRange.h24, now);
    expect(find.text('[RESUMEN]'), findsOneWidget);
    expect(find.text(statsTable(q.tempStats, q.humStats).join('\n')), findsOneWidget);
    await done(tester);
  });

  testWidgets('005 FR-2.o first run: both charts "-- sin datos suficientes", table "--", counts 0', (tester) async {
    await pump(tester);
    expect(find.text('-- sin datos suficientes'), findsNWidgets(2));
    expect(find.text(statsTable(null, null).join('\n')), findsOneWidget);
    expect(rich('rx_msgs 0 │ aperturas 0'), findsOneWidget);
    await done(tester);
  });

  testWidgets('005 FR-2.o readings in one slot: 1H, 24H and 7D draw charts, not "sin datos" (T10)', (tester) async {
    for (var s = 0; s < 4 * 60; s += 5) {
      history.add(now.subtract(Duration(seconds: s)), temp: 22, hum: 65, counted: true);
    }
    await pump(tester);
    for (final r in [HistRange.h24, HistRange.h1, HistRange.d7]) {
      if (r != HistRange.h24) await tester.tap(find.text(r.label)); // 24H starts selected, shown "[24H]"
      await tester.pump();
      final q = history.query(r, now);
      expect(find.text('-- sin datos suficientes'), findsNothing, reason: r.label);
      expect(find.text(textChart(q.temp, 1)!.join('\n')), findsOneWidget, reason: r.label);
      expect(find.text(textChart(q.hum, 0)!.join('\n')), findsOneWidget, reason: r.label);
    }
    await done(tester);
  });

  testWidgets('005 FR-2.p counts of the selected range under the title', (tester) async {
    for (var i = 0; i < 1204; i++) {
      history.add(now.subtract(Duration(seconds: i)), counted: true);
    }
    for (var i = 0; i < 3; i++) {
      history.add(now, opening: true);
    }
    history.add(now.subtract(const Duration(days: 2)), counted: true);
    await pump(tester);
    expect(rich('rx_msgs 1.204 │ aperturas 3'), findsOneWidget);
    await tester.tap(find.text('7D'));
    await tester.pump();
    expect(rich('rx_msgs 1.205 │ aperturas 3'), findsOneWidget);
    await done(tester);
  });

  testWidgets('005 FR-2.p redraws when a message arrives', (tester) async {
    store.registerReadings();
    await pump(tester);
    store.onMessage('climanet/temperatura', '22');
    await tester.pump();
    expect(rich('rx_msgs 1 │'), findsOneWidget);
    await done(tester);
  });
}

import 'package:climanet/history.dart';
import 'package:climanet/original/historial.dart';
import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 18, 14, 20); // a Wednesday
  late History history;

  setUp(() => history = History());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = ClimaStore(
      publish: (_, _, _) {},
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      clock: () => now,
      history: history,
    );
    await tester.pumpWidget(MaterialApp(theme: originalTheme(), home: Scaffold(body: HistorialScreen(store: store))));
  }

  Future<void> pick(WidgetTester tester, String range) async {
    await tester.tap(find.text(range));
    await tester.pump();
  }

  AxisChart chart(WidgetTester tester, int i) => tester.widgetList<AxisChart>(find.byType(AxisChart)).elementAt(i);

  List<String> xLabels(WidgetTester tester) => tester
      .widgetList<Text>(find.descendant(of: find.byKey(const ValueKey('x-labels')).first, matching: find.byType(Text)))
      .map((t) => t.data!)
      .toList();

  testWidgets('007 FR-2.e 005 FR-2.a the ranges, 24 horas first selected', (tester) async {
    await pump(tester);
    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('Lecturas recibidas desde el broker MQTT'), findsOneWidget);
    final seg = tester.widget<PillSegmented<HistRange>>(find.byType(PillSegmented<HistRange>));
    expect(seg.options.map((o) => o.$2), ['Última hora', '24 horas', '7 días']);
    expect(seg.selected, HistRange.h24);
  });

  testWidgets('007 FR-2.e 005 FR-2.b, FR-2.c 12 / 24 / 7 points, empty slots left out and joined', (tester) async {
    for (var h = 0; h < 24; h++) {
      if (h >= 3 && h <= 5) continue;
      final t = now.subtract(Duration(hours: h));
      history.add(t, temp: 20.0 + h % 4, hum: 50.0 + h);
    }
    history.add(now.subtract(const Duration(minutes: 10)), temp: 21, hum: 51); // a 2nd point for Última hora
    await pump(tester);
    expect(chart(tester, 0).values, hasLength(24));
    expect(chart(tester, 0).values.where((v) => v == null), hasLength(3));
    expect(chart(tester, 0).points, hasLength(21));
    final xs = chart(tester, 0).points.map((p) => p.dx).toList();
    expect(xs, orderedEquals([...xs]..sort()));
    await pick(tester, 'Última hora');
    expect(chart(tester, 0).values, hasLength(12));
    await pick(tester, '7 días');
    expect(chart(tester, 0).values, hasLength(7));
  });

  testWidgets('007 FR-2.e 005 FR-2.d x labels per range', (tester) async {
    history
      ..add(now.subtract(const Duration(minutes: 3)), temp: 20, hum: 50)
      ..add(now.subtract(const Duration(days: 2, minutes: 30)), temp: 21, hum: 51)
      ..add(now, temp: 22, hum: 52);
    await pump(tester);
    expect(xLabels(tester), ['14:00', '20:00', '02:00', '08:00', 'Ahora']);
    await pick(tester, 'Última hora');
    expect(xLabels(tester), ['-60 min', '-45', '-30', '-15', 'Ahora']);
    await pick(tester, '7 días');
    expect(xLabels(tester), ['Jue', 'Vie', 'Sáb', 'Dom', 'Lun', 'Mar', 'Mié']);
  });

  testWidgets('007 FR-2.e 005 FR-2.e y labels: ⌈max+0.5⌉, midpoint, ⌊min−0.5⌋', (tester) async {
    history
      ..add(now.subtract(const Duration(hours: 2)), temp: 21.2, hum: 41)
      ..add(now.subtract(const Duration(hours: 1)), temp: 23.1, hum: 60);
    await pump(tester);
    expect(chart(tester, 0).yLabels, ['24', '22.0', '20']);
    expect(chart(tester, 1).yLabels, ['61', '51', '40']); // lo ⌊40.5⌋=40, hi ⌈60.5⌉=61, mid 50.5
    expect(find.text('22.0'), findsOneWidget);
  });

  testWidgets('007 FR-2.e 005 FR-2.f Mín, Promedio, Máx with one decimal', (tester) async {
    history
      ..add(now.subtract(const Duration(hours: 2)), temp: 21.2, hum: 41)
      ..add(now.subtract(const Duration(hours: 1)), temp: 23.2, hum: 60);
    await pump(tester);
    for (final l in ['Mín', 'Promedio', 'Máx']) {
      expect(find.text(l), findsNWidgets(2));
    }
    for (final v in ['21.2', '22.2', '23.2', '41.0', '50.5', '60.0']) {
      expect(find.text(v), findsOneWidget, reason: v);
    }
  });

  testWidgets('007 FR-2.e 005 D8 one known slot draws from its position to the right edge', (tester) async {
    history.add(now.subtract(const Duration(hours: 12)), temp: 22, hum: 50);
    await pump(tester);
    expect(find.text('Sin datos suficientes'), findsNothing);
    expect(find.byType(AxisChart), findsNWidgets(2));
    final paint = find.descendant(of: find.byType(AxisChart).first, matching: find.byType(CustomPaint));
    final size = tester.getSize(paint);
    expect(
      tester.renderObject(paint),
      paints..path(includes: [Offset(size.width - 2, size.height - 4)], excludes: [Offset(2, size.height - 4)]),
    );
  });

  testWidgets('007 FR-2.e 005 D8 only a range with no points shows "Sin datos suficientes"', (tester) async {
    await pump(tester);
    expect(find.text('Sin datos suficientes'), findsNWidgets(2));
    expect(find.byType(AxisChart), findsNothing);
  });

  testWidgets('007 FR-2.e 005 FR-2.h message and opening counts of the range', (tester) async {
    for (var i = 0; i < 1204; i++) {
      history.add(now.subtract(Duration(minutes: i % 600)), counted: true);
    }
    for (var i = 0; i < 3; i++) {
      history.add(now.subtract(Duration(hours: i)), opening: true);
    }
    history.add(now.subtract(const Duration(days: 2)), opening: true); // outside 24 horas
    await pump(tester);
    expect(find.text('Mensajes recibidos'), findsOneWidget);
    expect(find.text('1.204'), findsOneWidget);
    expect(find.text('Aperturas de compuerta'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('007 FR-2.e charts carry a screen-reader label', (tester) async {
    history
      ..add(now.subtract(const Duration(hours: 2)), temp: 21.2, hum: 41)
      ..add(now.subtract(const Duration(hours: 1)), temp: 23.1, hum: 60);
    await pump(tester);
    expect(find.bySemanticsLabel('Gráfico de temperatura'), findsOneWidget);
    expect(find.bySemanticsLabel('Gráfico de humedad'), findsOneWidget);
  });

  testWidgets('007 FR-2.e 001 FR-3.c Historial targets meet 44×44', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}

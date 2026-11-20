import 'package:climanet/gate.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/screens/compuerta.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late List<(String, String, bool)> published;
  late ClimaStore store;

  setUp(() {
    now = DateTime(2026, 11, 20, 21, 32, 47);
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

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      home: Scaffold(body: CompuertaScreen(store: store)),
    ));
  }

  Future<void> msg(WidgetTester tester, String suffix, String payload) async {
    store.onMessage('climanet/$suffix', payload);
    await tester.pump();
  }

  Future<void> done(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  Finder rich(String s) => find.textContaining(s, findRichText: true);

  Color colorOf(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style!.color!;

  testWidgets('004 FR-1.h state text: -- fresh, ABIERTA, CERRADA', (tester) async {
    await pump(tester);
    expect(find.text('[SERVO] estado'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
    await msg(tester, 'estado', 'abierta');
    expect(find.text('ABIERTA'), findsOneWidget);
    await msg(tester, 'estado', 'cerrada');
    expect(find.text('CERRADA'), findsOneWidget);
    await done(tester);
  });

  testWidgets('004 FR-1.i 004 FR-6.f ang= and dist= beside the state', (tester) async {
    await pump(tester);
    expect(rich('ang=--'), findsOneWidget);
    expect(rich('dist=--cm'), findsOneWidget);
    await msg(tester, 'angulo', '45');
    await msg(tester, 'distancia', '32');
    expect(rich('ang=45°'), findsOneWidget);
    expect(rich('dist=32cm'), findsOneWidget);
    await done(tester);
  });

  testWidgets('004 FR-6.e state green while open, text colour otherwise', (tester) async {
    await pump(tester);
    await msg(tester, 'estado', 'abierta');
    expect(colorOf(tester, 'ABIERTA'), C.green);
    await msg(tester, 'estado', 'cerrada');
    expect(colorOf(tester, 'CERRADA'), C.text);
    await done(tester);
  });

  testWidgets('004 FR-6.g barrier drawing swaps with the state and is hidden from screen readers', (tester) async {
    await pump(tester);
    final closed = find.text(gateArt(false).join('\n'));
    final open = find.text(gateArt(true).join('\n'));
    expect(closed, findsOneWidget);
    expect(find.ancestor(of: closed, matching: find.byType(ExcludeSemantics)), findsWidgets);
    await msg(tester, 'estado', 'abierta');
    expect(open, findsOneWidget);
    expect(closed, findsNothing);
    await done(tester);
  });

  testWidgets('004 FR-2.i AUTO selected on a fresh store; 004 FR-2.e no action button', (tester) async {
    await pump(tester);
    final seg = tester.widget<Segmented<GateMode>>(find.byType(Segmented<GateMode>));
    expect(seg.selected, GateMode.auto);
    expect(seg.options.map((o) => o.$2), ['AUTO', 'MANUAL']);
    expect(find.textContaining('> ABRIR'), findsNothing);
    expect(find.textContaining('> CERRAR'), findsNothing);
    await done(tester);
  });

  testWidgets('004 FR-2.b tapping MANUAL publishes modo', (tester) async {
    await pump(tester);
    await tester.tap(find.text('MANUAL'));
    await tester.pump();
    expect(published, [('climanet/compuerta/modo', 'manual', true)]);
    await done(tester);
  });

  testWidgets('004 FR-2.j MANUAL: > ABRIR COMPUERTA when not open, > CERRAR COMPUERTA when open', (tester) async {
    await pump(tester);
    await msg(tester, 'compuerta/modo', 'manual');
    expect(find.text('> ABRIR COMPUERTA'), findsOneWidget);
    await tester.tap(find.text('> ABRIR COMPUERTA'));
    expect(published.last, ('climanet/compuerta/set', 'abrir', false));
    await msg(tester, 'estado', 'abierta');
    expect(find.text('> CERRAR COMPUERTA'), findsOneWidget);
    await done(tester);
  });

  testWidgets('004 FR-2.k AUTO hint with the opening distance', (tester) async {
    await pump(tester);
    await msg(tester, 'compuerta/umbral', '25');
    expect(find.text('si (dist < 25cm) abrir() si no cerrar()'), findsOneWidget);
    await msg(tester, 'compuerta/modo', 'manual');
    expect(find.textContaining('si (dist'), findsNothing);
    await done(tester);
  });

  testWidgets('004 FR-2.m disconnected: segments, action, slider, [-] and [+] disabled', (tester) async {
    store.onMessage('climanet/compuerta/modo', 'manual');
    store.onDisconnected();
    await pump(tester);
    expect(tester.widget<Segmented<GateMode>>(find.byType(Segmented<GateMode>)).onChanged, isNull);
    for (final l in ['> ABRIR COMPUERTA', '[-]', '[+]']) {
      expect(tester.widget<TermButton>(find.widgetWithText(TermButton, l)).onPressed, isNull, reason: l);
    }
    expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
    await done(tester);
  });

  testWidgets('004 FR-4.a slider 5–60 in steps of 1, at 20', (tester) async {
    await pump(tester);
    final s = tester.widget<Slider>(find.byType(Slider));
    expect((s.min, s.max, s.divisions, s.value), (5.0, 60.0, 55, 20.0));
    await done(tester);
  });

  testWidgets('004 FR-4.b releasing the slider publishes once', (tester) async {
    await pump(tester);
    final s = tester.widget<Slider>(find.byType(Slider));
    s.onChanged!(33);
    await tester.pump();
    expect(find.text('33cm'), findsOneWidget);
    expect(published, isEmpty);
    s.onChangeEnd!(33);
    await tester.pump();
    expect(published, [('climanet/compuerta/umbral', '33', true)]);
    await done(tester);
  });

  testWidgets('004 FR-4.f [+] and [-] nudge and publish', (tester) async {
    await pump(tester);
    await tester.tap(find.text('[+]'));
    await tester.pump();
    expect(find.text('21cm'), findsOneWidget);
    await tester.tap(find.text('[-]'));
    await tester.pump();
    expect(published.map((p) => p.$2), ['21', '20']);
    await done(tester);
  });

  testWidgets('004 FR-4.g 004 FR-4.h distance beside "distancia de apertura" and the scale', (tester) async {
    await pump(tester);
    await msg(tester, 'compuerta/umbral', '33');
    expect(find.text('distancia de apertura'), findsOneWidget);
    expect(find.text('33cm'), findsOneWidget);
    expect(find.text(umbralScale(33)), findsOneWidget);
    expect(find.text('→ pub climanet/compuerta/umbral (retenido)'), findsOneWidget);
    await done(tester);
  });

  testWidgets('004 FR-5.j no events → "-- sin eventos"', (tester) async {
    await pump(tester);
    expect(find.text('[EVENTOS]'), findsOneWidget);
    expect(find.text('-- sin eventos'), findsOneWidget);
    await done(tester);
  });

  testWidgets('004 FR-5.i 4 newest events, newest first, ABRE green, CIERRA amber', (tester) async {
    await pump(tester);
    await msg(tester, 'estado', 'cerrada');
    for (var i = 0; i < 5; i++) {
      now = DateTime(2026, 11, 20, 21, 33, i);
      await msg(tester, 'estado', i.isEven ? 'abierta' : 'cerrada');
    }
    final times = find.textContaining(RegExp(r'^21:33:0\d$'));
    expect(times, findsNWidgets(4));
    expect([for (final t in tester.widgetList<Text>(times)) t.data], ['21:33:04', '21:33:03', '21:33:02', '21:33:01']);
    expect(tester.widget<Text>(find.textContaining('ABRE').first).style!.color, C.green);
    expect(tester.widget<Text>(find.textContaining('CIERRA').first).style!.color, C.amber);
    expect(find.textContaining('auto'), findsNWidgets(4));
    expect(find.text('dist=--cm'), findsNWidgets(4));
    expect(find.text('-- sin eventos'), findsNothing);
    await done(tester);
  });

  testWidgets('004 FR-3.c 004 FR-3.d "! sin respuesta" in red after 5 s, gone on the commanded state', (tester) async {
    await pump(tester);
    store.selectMode(GateMode.manual);
    store.onMessage('climanet/estado', 'cerrada');
    await tester.pump();
    await tester.tap(find.text('> ABRIR COMPUERTA'));
    await tester.pump(const Duration(seconds: 5));
    expect(tester.widget<Text>(find.text('! sin respuesta')).style?.color, C.red);
    store.onMessage('climanet/estado', 'abierta');
    await tester.pump();
    expect(find.text('! sin respuesta'), findsNothing);
  });

}

import 'package:climanet/gate.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/screens/panel.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<int> calls;
  late List<(String, String, bool)> published;
  late ClimaStore store;

  setUp(() {
    calls = [];
    published = [];
    store = ClimaStore(
      publish: (t, p, r) => published.add((t, p, r)),
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      clock: () => DateTime(2026, 11, 20, 21, 33, 5),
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
      home: Scaffold(body: SingleChildScrollView(child: GateBox(store: store, goTo: calls.add))),
    ));
  }

  Future<void> msg(WidgetTester tester, String suffix, String payload) async {
    store.onMessage('climanet/$suffix', payload);
    await tester.pump();
  }

  Future<void> done(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  testWidgets('004 FR-7.c [04] COMPUERTA box: small drawing, state, "<angle>° · <mode>"', (tester) async {
    await pump(tester);
    expect(find.text('[04] COMPUERTA'), findsOneWidget);
    expect(find.text('--'), findsOneWidget);
    expect(find.text('-- · auto'), findsOneWidget);
    await msg(tester, 'angulo', '90');
    await msg(tester, 'estado', 'abierta');
    final art = find.text(gateArt(true, small: true).join('\n'));
    expect(art, findsOneWidget);
    expect(find.ancestor(of: art, matching: find.byType(ExcludeSemantics)), findsWidgets);
    expect(find.text('ABIERTA'), findsOneWidget);
    expect(tester.widget<Text>(find.text('ABIERTA')).style!.color, C.green);
    expect(find.text('90° · auto'), findsOneWidget);
    await msg(tester, 'compuerta/modo', 'manual');
    expect(find.text('90° · manual'), findsOneWidget);
    await done(tester);
  });

  testWidgets('004 FR-7.d tapping "detalle →" shows the Compuerta tab', (tester) async {
    await pump(tester);
    await tester.tap(find.text('detalle →'));
    expect(calls, [2]);
    await done(tester);
  });

  testWidgets('004 FR-2.e AUTO: no action button on the Panel', (tester) async {
    await pump(tester);
    expect(find.byType(TermButton), findsNothing);
    await done(tester);
  });

  testWidgets('004 FR-2.k AUTO hint "// abre si dist < <d>cm"', (tester) async {
    await pump(tester);
    expect(find.text('// abre si dist < 20cm'), findsOneWidget);
    await msg(tester, 'compuerta/umbral', '25');
    expect(find.text('// abre si dist < 25cm'), findsOneWidget);
    await done(tester);
  });

  testWidgets('004 FR-2.j 004 FR-2.l MANUAL: > ABRIR / > CERRAR and "// control manual"', (tester) async {
    await pump(tester);
    await msg(tester, 'compuerta/modo', 'manual');
    expect(find.text('// control manual'), findsOneWidget);
    expect(find.text('> ABRIR'), findsOneWidget);
    await tester.tap(find.text('> ABRIR'));
    expect(published.last, ('climanet/compuerta/set', 'abrir', false));
    await msg(tester, 'estado', 'abierta');
    expect(find.text('> CERRAR'), findsOneWidget);
    await done(tester);
  });

  testWidgets('004 FR-2.m disconnected: segments and action button disabled', (tester) async {
    store.onMessage('climanet/compuerta/modo', 'manual');
    store.onDisconnected();
    await pump(tester);
    expect(tester.widget<Segmented<GateMode>>(find.byType(Segmented<GateMode>)).onChanged, isNull);
    expect(tester.widget<TermButton>(find.byType(TermButton)).onPressed, isNull);
    await done(tester);
  });

  testWidgets('004 FR-3.c 004 FR-3.d "! sin respuesta" in red after 5 s, gone on the commanded state', (tester) async {
    await pump(tester);
    store.selectMode(GateMode.manual);
    await msg(tester, 'estado', 'Cerrado');
    await tester.tap(find.text('> ABRIR'));
    await tester.pump(const Duration(seconds: 5));
    final t = tester.widget<Text>(find.text('! sin respuesta'));
    expect(t.style?.color, C.red);
    await msg(tester, 'estado', 'Abierto');
    expect(find.text('! sin respuesta'), findsNothing);
  });

}

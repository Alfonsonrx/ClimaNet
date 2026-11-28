import 'package:climanet/original/compuerta.dart';
import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<(String, String, bool)> published;
  late DateTime now;
  late ClimaStore store;

  setUp(() {
    published = [];
    now = DateTime(2026, 11, 20, 21, 32, 7);
    store = ClimaStore(
      publish: (t, p, r) => published.add((t, p, r)),
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      clock: () => now,
    )
      ..registerReadings()
      ..registerGate();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: originalTheme(), home: Scaffold(body: CompuertaScreen(store: store))));
  }

  Future<void> msg(WidgetTester tester, TopicKey k, String payload) async {
    store.onMessage(store.topicSet.full(k), payload);
    await tester.pump();
  }

  Future<void> connect(WidgetTester tester) async {
    store.onConnected();
    await tester.pump();
  }

  Future<void> scrollTo(WidgetTester tester, Finder f) =>
      tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);

  Color color(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style!.color!;

  ButtonStyleButton? action(WidgetTester tester) {
    final f = find.ancestor(of: find.textContaining('compuerta', findRichText: true), matching: find.bySubtype<ButtonStyleButton>());
    return f.evaluate().isEmpty ? null : tester.widget<ButtonStyleButton>(f.first);
  }

  testWidgets('007 FR-2.d 004 FR-1.c, FR-6.a state Abierta / Cerrada / —, green while open', (tester) async {
    await pump(tester);
    expect(find.text('Compuerta'), findsOneWidget);
    expect(find.text('Servomotor controlado por distancia'), findsOneWidget);
    expect(find.text('Estado actual'), findsOneWidget);
    expect(find.text('—'), findsWidgets);
    await msg(tester, TopicKey.estado, 'abierta');
    expect(find.text('Abierta'), findsOneWidget);
    expect(color(tester, 'Abierta'), O.primary);
    await msg(tester, TopicKey.estado, 'cerrada');
    expect(color(tester, 'Cerrada'), O.ink);
  });

  testWidgets('007 FR-2.d 004 FR-1.g, FR-6.b angle chip and "Objeto a N cm"', (tester) async {
    await pump(tester);
    expect(find.text('Objeto a — cm'), findsOneWidget);
    await msg(tester, TopicKey.angulo, '45');
    await msg(tester, TopicKey.dist, '32');
    expect(find.text('45°'), findsOneWidget);
    expect(find.text('Objeto a 32 cm'), findsOneWidget);
  });

  testWidgets('007 FR-2.d 004 FR-6.c-d the arm rises 72° while open over 700 ms with overshoot', (tester) async {
    await pump(tester);
    AnimatedRotation arm() => tester.widget<AnimatedRotation>(find.descendant(of: find.byType(GateArm), matching: find.byType(AnimatedRotation)));
    expect(arm().turns, 0);
    expect(arm().duration, const Duration(milliseconds: 700));
    expect(arm().curve, const Cubic(0.3, 1.3, 0.5, 1));
    await msg(tester, TopicKey.estado, 'abierta');
    expect(arm().turns, -0.2);
    expect(find.bySemanticsLabel(RegExp('Barrera')), findsOneWidget);
  });

  testWidgets('007 FR-2.d 004 FR-2.a, FR-2.f 011 FR-7.e Automático selected with the tab hint', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.umbral, '25');
    final seg = tester.widget<PillSegmented<GateMode>>(find.byType(PillSegmented<GateMode>));
    expect(seg.options.map((o) => o.$2), ['Automático', 'Manual']);
    expect(seg.selected, GateMode.auto);
    expect(find.text('Compuerta se abre automáticamente a menos de 25 cm.'), findsOneWidget);
    expect(action(tester), isNull); // 004 FR-2.e
  });

  testWidgets('007 FR-2.d 004 FR-2.d 011 FR-7.e Manual shows Abrir compuerta / Cerrar compuerta, no automatic sentence', (tester) async {
    await pump(tester);
    await connect(tester);
    await tester.tap(find.text('Manual'));
    await tester.pump();
    expect(published.last, (store.topicSet.full(TopicKey.modo), 'manual', true));
    expect(find.text('Abrir compuerta'), findsOneWidget);
    expect(find.textContaining('se abre automáticamente'), findsNothing);
    await tester.tap(find.text('Abrir compuerta'));
    await tester.pump();
    expect(published.last, (store.topicSet.full(TopicKey.set), 'abrir', false));
    expect(find.text('—'), findsWidgets); // 004 FR-3.b: still the previous state
    await msg(tester, TopicKey.estado, 'abierta');
    expect(find.text('Cerrar compuerta'), findsOneWidget);
    await tester.pump(gateReplyWait);
  });

  testWidgets('004 FR-3.c original Compuerta shows "! sin respuesta" after 5 s', (tester) async {
    await pump(tester);
    await connect(tester);
    await msg(tester, TopicKey.modo, 'manual');
    await tester.tap(find.text('Abrir compuerta'));
    await tester.pump(gateReplyWait);
    expect(find.text('! sin respuesta'), findsOneWidget);
  });

  testWidgets('007 FR-2.d 004 FR-2.h disconnected disables mode, button and slider', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.modo, 'manual');
    expect(tester.widget<PillSegmented<GateMode>>(find.byType(PillSegmented<GateMode>)).onChanged, isNull);
    expect(action(tester)!.onPressed, isNull);
    expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
  });

  testWidgets('007 FR-2.d 004 FR-4.a, FR-4.e slider 5–60 at 20, value as "N cm"', (tester) async {
    await pump(tester);
    final s = tester.widget<Slider>(find.byType(Slider));
    expect((s.min, s.max, s.divisions, s.value), (5, 60, 55, 20));
    expect(find.text('Distancia de apertura'), findsOneWidget);
    expect(find.text('20 cm'), findsOneWidget);
    await msg(tester, TopicKey.umbral, '33');
    expect(find.text('33 cm'), findsOneWidget);
  });

  testWidgets('004 FR-4.b releasing the slider publishes the distance once', (tester) async {
    await pump(tester);
    await connect(tester);
    await scrollTo(tester, find.byType(Slider));
    tester.widget<Slider>(find.byType(Slider)).onChanged!(33);
    await tester.pump();
    expect(find.text('33 cm'), findsOneWidget);
    expect(published, isEmpty);
    tester.widget<Slider>(find.byType(Slider)).onChangeEnd!(33);
    await tester.pump();
    expect(published, [(store.topicSet.full(TopicKey.umbral), '33', true)]);
  });

  testWidgets('007 FR-2.d 004 FR-5.a-e 011 FR-7.g recent activity: titles, details, HH:MM, dots, 3 newest', (tester) async {
    await pump(tester);
    await scrollTo(tester, find.text('Sin actividad reciente'));
    await msg(tester, TopicKey.estado, 'cerrada'); // first state: no event
    expect(find.text('Sin actividad reciente'), findsOneWidget);
    await msg(tester, TopicKey.dist, '14');
    await msg(tester, TopicKey.estado, 'abierta');
    await scrollTo(tester, find.text('Abierta automáticamente'));
    expect(find.text('Objeto a 14 cm'), findsNWidgets(2)); // the chip and the event
    expect(find.text('21:32'), findsOneWidget);
    now = DateTime(2026, 11, 20, 21, 40);
    await msg(tester, TopicKey.estado, 'cerrada');
    expect(find.text('Cerrada automáticamente'), findsOneWidget);
    expect(find.text('Sin obstáculos cerca'), findsOneWidget);
    await msg(tester, TopicKey.modo, 'manual');
    now = DateTime(2026, 11, 20, 21, 45);
    await msg(tester, TopicKey.estado, 'abierta');
    now = DateTime(2026, 11, 20, 21, 50);
    await msg(tester, TopicKey.estado, 'cerrada');
    await scrollTo(tester, find.text('Cerrada manualmente'));
    expect(find.text('Abierta manualmente'), findsOneWidget);
    expect(find.text('Comando enviado a climanet/compuerta/set'), findsNWidgets(2));
    expect(find.text('Abierta automáticamente'), findsNothing); // only the 3 newest
    final y = [for (final t in ['21:50', '21:45', '21:40']) tester.getTopLeft(find.text(t)).dy];
    expect(y, orderedEquals([...y]..sort()));
    final dots = tester.widgetList<Container>(find.byKey(const ValueKey('event-dot')));
    expect([for (final d in dots) (d.decoration as BoxDecoration).color], [O.offDot, O.okDot, O.offDot]);
  });

  testWidgets('007 FR-2.d 001 FR-3.c Compuerta targets meet 44×44', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await connect(tester);
    await msg(tester, TopicKey.modo, 'manual');
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}

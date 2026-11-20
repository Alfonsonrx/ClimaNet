import 'package:climanet/original/theme.dart';
import 'package:climanet/original/topicos.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:climanet/topics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const red = Color(0xFFC0392B);
const green = Color(0xFF2E9E3A);

void main() {
  late List<TopicSet> saves;
  late ClimaStore store;

  ClimaStore makeStore([TopicSet? topics]) => ClimaStore(
        publish: (t, p, r) {},
        connect: (_) {},
        disconnect: () {},
        saveSettings: (_) {},
        settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
        topics: topics,
        saveTopics: saves.add,
      )
        ..registerReadings()
        ..registerGate();

  setUp(() {
    saves = [];
    store = makeStore();
  });

  Future<void> pumpEditor(WidgetTester tester, [Widget? home]) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: originalTheme(), home: home ?? TopicosScreen(store: store)));
  }

  Finder field(TopicKey? k) => find.byKey(ValueKey('field-${k?.key ?? 'prefix'}'));

  Future<void> type(WidgetTester tester, TopicKey? k, String text) async {
    await tester.enterText(field(k), text);
    await tester.pump();
  }

  Set<Color> borders(WidgetTester tester, TopicKey? k) {
    final d = tester.widget<TextField>(field(k)).decoration!;
    return {for (final b in [d.enabledBorder, d.focusedBorder]) (b as OutlineInputBorder).borderSide.color};
  }

  VoidCallback? guardar(WidgetTester tester) => tester
      .widget<ButtonStyleButton>(
          find.ancestor(of: find.text('Guardar y resuscribir'), matching: find.bySubtype<ButtonStyleButton>()))
      .onPressed;

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pump();
  }

  Widget opener() => Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TopicosScreen(store: store))),
          child: const Text('conexion'),
        ),
      );

  testWidgets('007 FR-3.b the editor is titled Tópicos MQTT with its subtitle and back link', (tester) async {
    await pumpEditor(tester);
    expect(find.text('Tópicos MQTT'), findsOneWidget);
    expect(find.text('Cámbialos si tu estación publica en otros tópicos'), findsOneWidget);
    expect(find.text('‹ Conexión'), findsOneWidget);
  });

  testWidgets('007 FR-3.c prefix field, six SUB and two PUB labelled rows', (tester) async {
    await pumpEditor(tester);
    expect(find.text('Prefijo base'), findsOneWidget);
    expect(find.text('Se antepone a todos los tópicos de abajo.'), findsOneWidget);
    expect(find.text('SUB'), findsOneWidget);
    expect(find.text('LA ESTACIÓN PUBLICA'), findsOneWidget);
    expect(find.text('PUB'), findsOneWidget);
    expect(find.text('LA APP PUBLICA'), findsOneWidget);
    const labels = {
      TopicKey.temp: 'Temperatura', TopicKey.hum: 'Humedad', TopicKey.dist: 'Distancia', //
      TopicKey.estado: 'Estado', TopicKey.angulo: 'Ángulo', TopicKey.modo: 'Modo',
      TopicKey.set: 'Comando', TopicKey.umbral: 'Umbral',
    };
    final sub = tester.getTopLeft(find.text('LA ESTACIÓN PUBLICA')).dy;
    final pub = tester.getTopLeft(find.text('LA APP PUBLICA')).dy;
    for (final MapEntry(key: k, value: label) in labels.entries) {
      expect(find.text(label), findsOneWidget, reason: label);
      final y = tester.getCenter(find.text(label)).dy;
      expect(tester.getCenter(field(k)).dy, closeTo(y, 6), reason: label);
      expect(y > pub, k.group == TopicDir.pub, reason: label);
      expect(y > sub, isTrue);
      expect(tester.widget<TextField>(field(k)).controller!.text, k.defaultSuffix);
    }
    expect(tester.widget<TextField>(field(null)).controller!.text, 'climanet/');
  });

  testWidgets('007 FR-3.d invalid border red, valid change green, otherwise neutral', (tester) async {
    await pumpEditor(tester);
    expect(borders(tester, TopicKey.temp), {O.border});
    await type(tester, TopicKey.temp, 'a b');
    expect(borders(tester, TopicKey.temp), {red});
    await type(tester, TopicKey.temp, 't2');
    expect(borders(tester, TopicKey.temp), {green});
    expect(borders(tester, TopicKey.hum), {O.border});
    await type(tester, null, '');
    expect(borders(tester, null), {red});
  });

  testWidgets('007 FR-3.e the status follows the edits', (tester) async {
    await pumpEditor(tester);
    expect(find.text('Sin cambios respecto a lo guardado'), findsOneWidget);
    await type(tester, TopicKey.temp, 'a#');
    expect(find.text('Revisa los tópicos en rojo: sin espacios, sin # ni +.'), findsOneWidget);
    await type(tester, TopicKey.temp, 'datos');
    await type(tester, TopicKey.hum, 'datos');
    expect(find.text('Revisa los tópicos en rojo: hay tópicos repetidos.'), findsOneWidget);
    await type(tester, TopicKey.hum, 'humedad');
    expect(find.text('1 cambio sin guardar'), findsOneWidget);
    await type(tester, TopicKey.dist, 'd2');
    expect(find.text('2 cambios sin guardar'), findsOneWidget);
  });

  testWidgets('007 FR-3.f save is disabled while invalid or unchanged', (tester) async {
    await pumpEditor(tester);
    expect(guardar(tester), isNull);
    await type(tester, TopicKey.temp, 'a b');
    expect(guardar(tester), isNull);
    await type(tester, TopicKey.temp, 't2');
    expect(guardar(tester), isNotNull);
    await type(tester, TopicKey.temp, 'temperatura');
    expect(guardar(tester), isNull);
  });

  testWidgets('007 FR-3.g save stores the set and reports the subscription count', (tester) async {
    await pumpEditor(tester);
    await type(tester, TopicKey.temp, 't2');
    await tap(tester, 'Guardar y resuscribir');
    expect(saves, [TopicSet.defaults.withSuffix(TopicKey.temp, 't2')]);
    expect(find.text('Guardado · suscrito a 7 tópicos'), findsOneWidget);
    expect(guardar(tester), isNull);
    await type(tester, TopicKey.hum, 'h2');
    expect(find.text('Guardado · suscrito a 7 tópicos'), findsNothing);
  });

  testWidgets('007 FR-3.h Restaurar fills the defaults without saving', (tester) async {
    store = makeStore(TopicSet.defaults.withPrefix('x/').withSuffix(TopicKey.temp, 't2'));
    await pumpEditor(tester);
    await type(tester, TopicKey.temp, 't3');
    await tap(tester, 'Restaurar');
    expect(tester.widget<TextField>(field(null)).controller!.text, 'climanet/');
    for (final k in TopicKey.values) {
      expect(tester.widget<TextField>(field(k)).controller!.text, k.defaultSuffix);
    }
    expect(saves, isEmpty);
    expect(store.topicSet.prefix, 'x/');
    expect(find.text('Tópicos predeterminados restaurados (sin guardar)'), findsOneWidget);
    await type(tester, TopicKey.temp, 't4');
    expect(find.text('Tópicos predeterminados restaurados (sin guardar)'), findsNothing);
  });

  testWidgets('007 FR-3.i ‹ Conexión returns and drops unsaved edits', (tester) async {
    await pumpEditor(tester, opener());
    await tap(tester, 'conexion');
    await tester.pump(const Duration(seconds: 1));
    await type(tester, TopicKey.temp, 't2');
    await tap(tester, '‹ Conexión');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Tópicos MQTT'), findsNothing);
    expect(find.text('conexion'), findsOneWidget);
    expect(store.topicSet, TopicSet.defaults);
    expect(saves, isEmpty);
  });

  testWidgets('007 FR-3.b 001 FR-3.c the editor meets the 44×44 tap target guideline', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpEditor(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await type(tester, TopicKey.temp, 't2');
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}

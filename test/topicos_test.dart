import 'package:climanet/persist.dart';
import 'package:climanet/screens/topicos.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/topics.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
  )..registerReadings();

  setUp(() {
    saves = [];
    store = makeStore();
  });

  Future<void> pumpEditor(WidgetTester tester, [Widget? home]) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: home ?? TopicosScreen(store: store),
      ),
    );
  }

  Finder field(TopicKey? k) =>
      find.byKey(ValueKey('field-${k?.key ?? 'prefix'}'));

  Future<void> type(WidgetTester tester, TopicKey? k, String text) async {
    await tester.enterText(field(k), text);
    await tester.pump();
  }

  Set<Color> borders(WidgetTester tester, TopicKey? k) {
    final d = tester.widget<TextField>(field(k)).decoration!;
    return {
      for (final b in [d.enabledBorder, d.focusedBorder])
        (b as OutlineInputBorder).borderSide.color,
    };
  }

  VoidCallback? guardar(WidgetTester tester) => tester
      .widget<TermButton>(find.widgetWithText(TermButton, '[ :w GUARDAR ]'))
      .onPressed;

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pump();
  }

  Future<void> done(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  testWidgets('006 FR-2.b the editor is titled TOPICS.CONF with its comment', (
    tester,
  ) async {
    await pumpEditor(tester);
    expect(find.text('TOPICS.CONF'), findsOneWidget);
    expect(find.text('// edita si tu firmware usa otros tópicos'), findsOneWidget);
    await done(tester);
  });

  testWidgets('006 FR-2.c prefix, six SUB and two PUB rows with the prefix before each suffix', (
    tester,
  ) async {
    await pumpEditor(tester);
    expect(find.text('[PREFIX]'), findsOneWidget);
    expect(find.text('[SUB] ← estación'), findsOneWidget);
    expect(find.text('[PUB] → app'), findsOneWidget);
    for (final label in [
      'prefix', 'temp', 'hum', 'dist', 'estado', 'angulo', 'modo', 'set', 'umbral', //
    ]) {
      // estado/angulo are also default suffixes, so match Text widgets only.
      expect(
        find.byWidgetPredicate((w) => w is Text && w.data == label),
        findsOneWidget,
        reason: label,
      );
    }
    expect(tester.widget<TextField>(field(null)).controller!.text, 'climanet/');
    for (final k in TopicKey.values) {
      expect(
        tester.widget<TextField>(field(k)).controller!.text,
        k.defaultSuffix,
      );
      expect(
        find.descendant(of: field(k), matching: find.text('climanet/')),
        findsOneWidget,
        reason: k.key,
      );
    }
    // SUB rows sit under [SUB], PUB rows under [PUB].
    final sub = tester.getTopLeft(find.text('[SUB] ← estación')).dy;
    final pub = tester.getTopLeft(find.text('[PUB] → app')).dy;
    expect(tester.getTopLeft(field(TopicKey.modo)).dy, inInclusiveRange(sub, pub));
    expect(tester.getTopLeft(field(TopicKey.set)).dy, greaterThan(pub));
    await done(tester);
  });

  testWidgets('006 FR-2.g an invalid field shows a red ! and a red border', (
    tester,
  ) async {
    await pumpEditor(tester);
    expect(find.text('!'), findsNothing);
    await type(tester, TopicKey.temp, 'a b');
    expect(find.text('!'), findsOneWidget);
    expect(tester.widget<Text>(find.text('!')).style!.color, C.red);
    expect(borders(tester, TopicKey.temp), {C.red});
    expect(borders(tester, TopicKey.hum), isNot({C.red}));
    await done(tester);
  });

  testWidgets('006 FR-2.g an invalid prefix is marked too', (tester) async {
    await pumpEditor(tester);
    await type(tester, null, 'a b/');
    expect(find.text('!'), findsOneWidget);
    expect(borders(tester, null), {C.red});
    await done(tester);
  });

  testWidgets('006 FR-2.g a valid change shows an amber ~ and an amber border', (
    tester,
  ) async {
    await pumpEditor(tester);
    expect(find.text('~'), findsNothing);
    await type(tester, TopicKey.temp, 't2');
    expect(find.text('~'), findsOneWidget);
    expect(tester.widget<Text>(find.text('~')).style!.color, C.amber);
    expect(borders(tester, TopicKey.temp), {C.amber});
    expect(find.text('!'), findsNothing);
    await done(tester);
  });

  testWidgets('006 FR-2.h a prefix change lists three pairs and "+5 cambios más"', (
    tester,
  ) async {
    await pumpEditor(tester);
    await type(tester, null, 'e2/');
    expect(find.text('-'), findsNWidgets(3));
    expect(find.text('+'), findsNWidgets(3));
    expect(find.text('…'), findsOneWidget);
    expect(find.text('+5 cambios más'), findsOneWidget);
    expect(find.text('climanet/temperatura'), findsOneWidget);
    expect(find.text('e2/temperatura'), findsOneWidget);
    expect(tester.widget<Text>(find.text('-').first).style!.color, C.red);
    expect(tester.widget<Text>(find.text('+').first).style!.color, C.green);
    expect(tester.widget<Text>(find.text('…')).style!.color, C.muted);
    await done(tester);
  });

  testWidgets('006 FR-2.h one suffix change lists one - and one + line', (
    tester,
  ) async {
    await pumpEditor(tester);
    await type(tester, TopicKey.temp, 't2');
    expect(find.text('-'), findsOneWidget);
    expect(find.text('+'), findsOneWidget);
    expect(find.text('climanet/temperatura'), findsOneWidget);
    expect(find.text('climanet/t2'), findsOneWidget);
    expect(find.text('…'), findsNothing);
    await done(tester);
  });

  testWidgets('006 FR-2.i with nothing changed [DIFF] says so', (tester) async {
    await pumpEditor(tester);
    expect(find.text('[DIFF]'), findsOneWidget);
    expect(find.text('sin cambios respecto al guardado'), findsOneWidget);
    await type(tester, TopicKey.temp, 't2');
    expect(find.text('sin cambios respecto al guardado'), findsNothing);
    await type(tester, TopicKey.temp, 'temperatura');
    expect(find.text('sin cambios respecto al guardado'), findsOneWidget);
    await done(tester);
  });

  testWidgets('006 FR-2.j the status line follows the edits', (tester) async {
    await pumpEditor(tester);
    expect(find.text('# sin cambios'), findsOneWidget);
    expect(tester.widget<Text>(find.text('# sin cambios')).style!.color, C.muted);

    await type(tester, TopicKey.temp, 'a b');
    const bad = '! tópico inválido: sin espacios, sin # ni +';
    expect(find.text(bad), findsOneWidget);
    expect(tester.widget<Text>(find.text(bad)).style!.color, C.red);

    await type(tester, TopicKey.temp, 'datos');
    await type(tester, TopicKey.hum, 'datos');
    expect(find.text('! tópico repetido'), findsOneWidget);

    await type(tester, TopicKey.hum, 'humedad');
    await type(tester, TopicKey.dist, 'd2');
    expect(find.text('~ 2 cambios sin guardar'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('~ 2 cambios sin guardar')).style!.color,
      C.amber,
    );
    await done(tester);
  });

  testWidgets('006 FR-2.k GUARDAR is disabled until a valid change exists', (
    tester,
  ) async {
    await pumpEditor(tester);
    expect(guardar(tester), isNull);
    await type(tester, TopicKey.temp, 'a b');
    expect(guardar(tester), isNull);
    await type(tester, TopicKey.temp, 't2');
    expect(guardar(tester), isNotNull);
    await type(tester, TopicKey.temp, 'temperatura');
    expect(guardar(tester), isNull);
    await type(tester, null, '');
    expect(guardar(tester), isNull);
    await done(tester);
  });

  testWidgets('006 FR-2.l GUARDAR saves the edited set and reports the resub count', (
    tester,
  ) async {
    await pumpEditor(tester);
    await type(tester, TopicKey.temp, 't2');
    await tap(tester, '[ :w GUARDAR ]');
    expect(saves, [TopicSet.defaults.withSuffix(TopicKey.temp, 't2')]);
    expect(saves.single.full(TopicKey.temp), 'climanet/t2');
    expect(find.text('OK guardado · resub 3 tópicos'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('OK guardado · resub 3 tópicos')).style!.color,
      C.green,
    );
    expect(find.text('sin cambios respecto al guardado'), findsOneWidget);
    expect(guardar(tester), isNull);
    await type(tester, TopicKey.hum, 'h2');
    expect(find.text('OK guardado · resub 3 tópicos'), findsNothing);
    await done(tester);
  });

  testWidgets('006 FR-2.m RESET fills the defaults without saving them', (
    tester,
  ) async {
    store = makeStore(
      TopicSet.defaults.withPrefix('x/').withSuffix(TopicKey.temp, 't2'),
    );
    await pumpEditor(tester);
    expect(tester.widget<TextField>(field(null)).controller!.text, 'x/');
    expect(tester.widget<TextField>(field(TopicKey.temp)).controller!.text, 't2');
    await type(tester, TopicKey.temp, 't3');
    await tap(tester, '[ RESET ]');
    expect(tester.widget<TextField>(field(null)).controller!.text, 'climanet/');
    for (final k in TopicKey.values) {
      expect(
        tester.widget<TextField>(field(k)).controller!.text,
        k.defaultSuffix,
      );
    }
    expect(saves, isEmpty);
    expect(store.topicSet.prefix, 'x/');
    expect(find.text('~ 8 cambios sin guardar'), findsOneWidget);
    await done(tester);
  });

  testWidgets('006 FR-2.n ← MQTT returns and drops unsaved edits', (tester) async {
    await pumpEditor(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => TopicosScreen(store: store)),
          ),
          child: const Text('conexion'),
        ),
      ),
    );
    await tap(tester, 'conexion');
    await tester.pump(const Duration(seconds: 1));
    await type(tester, TopicKey.temp, 't2');
    await tap(tester, '← MQTT');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('TOPICS.CONF'), findsNothing);
    expect(find.text('conexion'), findsOneWidget);
    expect(store.topicSet, TopicSet.defaults);
    expect(saves, isEmpty);
    await done(tester);
  });

  testWidgets('001 FR-3.c the editor meets the iOS tap target guideline', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpEditor(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await type(tester, TopicKey.temp, 't2');
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
    await done(tester);
  });
}

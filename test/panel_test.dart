import 'package:climanet/main.dart';
import 'package:climanet/original/compuerta.dart' as o;
import 'package:climanet/original/conexion.dart' as o;
import 'package:climanet/original/historial.dart' as o;
import 'package:climanet/original/panel.dart' as o;
import 'package:climanet/persist.dart';
import 'package:climanet/readings.dart';
import 'package:climanet/screens/compuerta.dart';
import 'package:climanet/screens/conexion.dart';
import 'package:climanet/screens/historial.dart';
import 'package:climanet/screens/panel.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'original_fonts.dart';

const techLogo = AssetImage('assets/images/santo_tomas_tech.png');
const station = '// estación meteorológica iot';
const career = '// Ingeniería en Informática';
const campus = '// Sede Arica · estación IoT';
const rxLine = 'rx 21:33:05 · msg #1.205';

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

  /// A [window] this wide at [textScale], with the bundled fonts (011 plan §5).
  Future<void> setUpWindow(WidgetTester tester, double window, double textScale) async {
    tester.view.physicalSize = Size(window, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await loadOriginalFonts();
  }

  /// The width the app gives the Panel's content: capped from 600 px.
  double contentWidth(double window) =>
      window < 600 ? window - 32 : (window - 88 - 32).clamp(0.0, window < 900 ? 720.0 : 1200.0);

  /// The Panel at the width the app gives it: beside the 88 px rail from 600 px.
  Future<void> pumpPanelAt(WidgetTester tester, double window) async {
    await setUpWindow(tester, window, 1);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      home: Scaffold(
        body: Row(children: [
          if (window >= 600) const SizedBox(width: 88),
          Expanded(child: PanelScreen(store: store, goTo: calls.add)),
        ]),
      ),
    ));
  }

  /// The header alone at the width the app gives it.
  Future<void> pumpHeader(WidgetTester tester, double window, {double textScale = 1}) async {
    await setUpWindow(tester, window, textScale);
    await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: contentWidth(window), child: const TechPanelHeader(rx: rxLine)),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(MediaQuery.textScalerOf(tester.element(find.byType(TechPanelHeader))).scale(10), closeTo(10 * textScale, .001));
  }

  /// The number of visual lines a text is drawn on.
  int lines(WidgetTester tester, String text) => {
        for (final box in tester
            .renderObject<RenderParagraph>(find.text(text))
            .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length)))
          box.top,
      }.length;

  double naturalWidth(WidgetTester tester, String text) =>
      tester.renderObject<RenderParagraph>(find.text(text)).getMaxIntrinsicWidth(double.infinity);

  for (final window in [390.0, 768.0, 899.0]) {
    testWidgets('011 FR-5.b the two career comment lines above the title, not the station comment, at $window',
        (tester) async {
      await pumpPanelAt(tester, window);
      expect(find.text(station), findsNothing);
      final ys = [for (final t in [career, campus, 'PANEL_EN_VIVO']) tester.getTopLeft(find.text(t)).dy];
      expect(ys[0], lessThan(ys[1]));
      expect(ys[1], lessThan(ys[2]));
      await done(tester);
    });

    testWidgets('011 FR-5.a 011 FR-1.d the logo 46 high right of the title block, centres level, at $window',
        (tester) async {
      store.onMessage('other/topic', 'x');
      await pumpPanelAt(tester, window);
      final logo = tester.getRect(find.image(techLogo));
      expect(logo.height, closeTo(46, .001));
      expect(logo.width / logo.height, closeTo(12 / 5, .001));
      expect(tester.widget<Image>(find.image(techLogo)).fit, BoxFit.contain);
      final header = tester.getRect(find.byType(TechPanelHeader));
      expect(header.width, contentWidth(window));
      expect(logo.right, closeTo(header.right, .001));
      final block = [
        for (final f in [find.text(career), find.text(campus), find.text('PANEL_EN_VIVO'), find.text('_'), find.textContaining('msg #')])
          tester.getRect(f),
      ];
      for (final r in block) {
        expect(r.right, lessThanOrEqualTo(logo.left - 12 + .001));
      }
      expect(logo.center.dy, closeTo((block.first.top + block.last.bottom) / 2, .001));
      await done(tester);
    });
  }

  testWidgets('011 FR-5.a 011 FR-5.b at 900 not the phone header: station comment, no career lines, no 46 px logo',
      (tester) async {
    await pumpPanelAt(tester, 900);
    expect(find.text(station), findsOneWidget);
    expect(find.text(career), findsNothing);
    expect(find.text(campus), findsNothing);
    expect(tester.widgetList<Image>(find.byType(Image)).where((i) => i.height == 46), isEmpty);
    expect(tester.getTopLeft(find.text(station)).dy, lessThan(tester.getTopLeft(find.text('PANEL_EN_VIVO')).dy));
    await done(tester);
  });

  testWidgets('011 FR-5.c the logo has the school\'s screen-reader name', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPanelAt(tester, 390);
    const name = 'Santo Tomás Instituto Profesional';
    expect(find.bySemanticsLabel(name), findsOneWidget);
    expect(tester.getSemantics(find.bySemanticsLabel(name)), matchesSemantics(label: name, isImage: true));
    handle.dispose();
    await done(tester);
  });

  testWidgets('011 FR-1.b the header draws only the image file shipped with the app', (tester) async {
    await pumpHeader(tester, 390);
    expect(tester.widgetList<Image>(find.byType(Image)).map((i) => i.image), [techLogo]);
    expect((await rootBundle.load(techLogo.assetName)).lengthInBytes, greaterThan(0));
    await done(tester);
  });

  testWidgets('011 FR-1.f both styles show neither mark on Historial, Compuerta, Conexión or the topic editor',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    store.registerGate();
    for (final (style, nav, tabs, edit, editor) in [
      (AppStyle.tech, TermNav, ['HISTORIAL', 'COMPUERTA', 'CONEXIÓN'], '[EDIT]', 'TOPICS.CONF'),
      (AppStyle.original, NavigationBar, ['Historial', 'Compuerta', 'Conexión'], 'Editar', 'Tópicos MQTT'),
    ]) {
      store.setStyle(style);
      await tester.pumpWidget(ClimaApp(
        store: store,
        screens: (goTo) => [
          PanelScreen(store: store, goTo: goTo),
          HistorialScreen(store: store),
          CompuertaScreen(store: store),
          ConexionScreen(store: store),
        ],
        originalScreens: (goTo) => [
          o.PanelScreen(store: store, goTo: goTo),
          o.HistorialScreen(store: store),
          o.CompuertaScreen(store: store),
          o.ConexionScreen(store: store),
        ],
      ));
      expect(find.byType(Image), findsWidgets, reason: '$style Panel: the finder sees the marks');
      for (final tab in tabs) {
        await tester.tap(find.descendant(of: find.byType(nav), matching: find.text(tab)));
        await tester.pump();
        expect(find.byType(Image), findsNothing, reason: '$style $tab');
      }
      await tester.ensureVisible(find.text(edit));
      await tester.pump();
      await tester.tap(find.text(edit));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(editor), findsOneWidget);
      expect(find.byType(Image), findsNothing, reason: '$style topic editor');
      await done(tester);
    }
  });

  for (final window in [320.0, 360.0, 390.0, 599.0, 600.0, 899.0]) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('011 FR-4.a 011 FR-4.d no overflow and a full-size logo, at $window, text $textScale', (tester) async {
        await pumpHeader(tester, window, textScale: textScale); // expects no exception
        final header = tester.getRect(find.byType(TechPanelHeader));
        final logo = tester.getRect(find.image(techLogo));
        expect(logo.width, closeTo(110.4, .001));
        expect(logo.height, closeTo(46, .001));
        expect(logo.right, closeTo(header.right, .001));
        await done(tester);
      });
    }
  }

  for (final window in [900.0, 1280.0, 1920.0]) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('011 FR-4.a no overflow, at $window, text $textScale', (tester) async {
        await pumpHeader(tester, window, textScale: textScale); // expects no exception
        await done(tester);
      });
    }
  }

  testWidgets('011 FR-4.c at 320 and text 1.3 the comment and rx lines wrap inside their column', (tester) async {
    await pumpHeader(tester, 320, textScale: 1.3);
    final header = tester.getRect(find.byType(TechPanelHeader));
    final logo = tester.getRect(find.image(techLogo));
    for (final text in [career, campus, rxLine]) {
      expect(lines(tester, text), greaterThan(1), reason: text);
      final r = tester.getRect(find.text(text));
      expect(r.left, greaterThanOrEqualTo(header.left), reason: text);
      expect(r.right, lessThanOrEqualTo(logo.left - 12 + .001), reason: text);
    }
    await done(tester);
  });

  testWidgets('011 FR-4.e at 320 and text 1.3 the title shrinks and stays on one line', (tester) async {
    await pumpHeader(tester, 320, textScale: 1.3);
    final logo = tester.getRect(find.image(techLogo));
    final title = tester.getRect(find.text('PANEL_EN_VIVO'));
    expect(title.width, lessThan(naturalWidth(tester, 'PANEL_EN_VIVO') - 1));
    expect(lines(tester, 'PANEL_EN_VIVO'), 1);
    expect(tester.getRect(find.text('_')).right, lessThanOrEqualTo(logo.left - 12 + .001));
    await done(tester);
  });

  testWidgets('011 FR-4.e at 390 the title fits and keeps its size', (tester) async {
    await pumpHeader(tester, 390);
    expect(tester.getRect(find.text('PANEL_EN_VIVO')).width, closeTo(naturalWidth(tester, 'PANEL_EN_VIVO'), .001));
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

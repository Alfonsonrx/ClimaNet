import 'package:climanet/original/panel.dart';
import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'original_fonts.dart';
import 'original_responsive_shell_test.dart' show pumpOriginal;

void main() {
  late List<int> goTo;
  late List<(String, String, bool)> published;
  late DateTime now;
  late ClimaStore store;

  setUp(() {
    goTo = [];
    published = [];
    now = DateTime(2026, 11, 20, 21, 33, 5);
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

  Future<void> pump(WidgetTester tester, {double width = 390}) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: originalTheme(),
      home: Scaffold(body: PanelScreen(store: store, goTo: goTo.add)),
    ));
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

  testWidgets('011 FR-7.a the Original Panel is titled "Monitoreo en Tiempo Real"', (tester) async {
    await pump(tester);
    expect(find.text('Monitoreo en Tiempo Real'), findsOneWidget);
    expect(find.text('Panel en vivo'), findsNothing);
  });

  /// The title and "Actualizado" at [width]: nothing before a message, the time after any one.
  Future<(Rect, Rect)> titleLine(WidgetTester tester, double width) async {
    await loadOriginalFonts();
    await pump(tester, width: width);
    expect(find.textContaining('Actualizado'), findsNothing);
    await msg(tester, TopicKey.angulo, '10');
    return (
      tester.getRect(find.text('Monitoreo en Tiempo Real')),
      tester.getRect(find.text('Actualizado 21:33:05')),
    );
  }

  testWidgets('011 FR-7.b 003 FR-1.e at 900 px any message shows "Actualizado HH:MM:SS" at the right end of the title line', (tester) async {
    final (title, updated) = await titleLine(tester, 900);
    expect(updated.left, greaterThan(title.right));
    expect(updated.bottom, title.bottom);
    expect(updated.right, tester.getRect(find.byType(BrandHeader)).right);
  });

  testWidgets('011 FR-7.c 003 FR-1.e at 390 px any message shows "Actualizado HH:MM:SS" below the title', (tester) async {
    final (title, updated) = await titleLine(tester, 390);
    expect(updated.top, greaterThanOrEqualTo(title.bottom));
    expect(updated.left, title.left);
  });

  testWidgets('011 FR-7.d at 320 px and 130 % text the title wraps onto more lines', (tester) async {
    await loadOriginalFonts();
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, width: 320);
    final title = find.text('Monitoreo en Tiempo Real');
    expect(MediaQuery.textScalerOf(tester.element(title)).scale(10), closeTo(13, 1e-9));
    expect(tester.getSize(title).height, greaterThanOrEqualTo(2 * 22 * 1.3)); // two lines or more
    expect(tester.getSize(title).width, lessThanOrEqualTo(320 - 40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('011 FR-4.a header and title line fit from 320 to 1920 px at 100 % and 130 % text', (tester) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final scale in [1.0, 1.3]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      for (final w in [320.0, 360.0, 390.0, 599.0, 600.0, 899.0, 900.0, 1280.0, 1920.0]) {
        final s = await pumpOriginal(tester, w); // the whole app: the rail takes its share
        s.onMessage(s.topicSet.full(TopicKey.angulo), '10');
        await tester.pump();
        final title = find.text('Monitoreo en Tiempo Real');
        expect(MediaQuery.textScalerOf(tester.element(title)).scale(10), closeTo(10 * scale, 1e-9));
        final content = tester.getRect(find.byType(BrandHeader));
        for (final f in [title, find.textContaining('Actualizado')]) {
          final r = tester.getRect(f);
          expect(r.left, greaterThanOrEqualTo(content.left), reason: '$w × $scale');
          expect(r.right, lessThanOrEqualTo(content.right + 0.01), reason: '$w × $scale');
        }
        expect(tester.takeException(), isNull, reason: '$w × $scale');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('007 FR-2.c 003 FR-1.g a reading not yet received shows "—"', (tester) async {
    await pump(tester);
    expect(find.text('—'), findsNWidgets(6)); // temp, hum, dist, Mín, Máx, and the gate pill
    expect(find.text('--'), findsNothing);
  });

  testWidgets('011 FR-1.a Original Panel header shows the Santo Tomás logo and the ClimaNet wordmark, no thermometer tile or text', (tester) async {
    await pump(tester);
    Finder image(String file) => find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/images/$file');
    expect(image('santo_tomas.png'), findsOneWidget);
    expect(image('climanet.png'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is IconTile && w.icon is Icon && (w.icon as Icon).icon == Icons.thermostat), findsNothing);
    expect(find.text('ClimaNet'), findsNothing);
    expect(find.text('Estación · Sede Arica'), findsNothing);
  });

  testWidgets('011 FR-3.c expanded: the header spans both columns above the title; at 390 it is one column wide', (tester) async {
    await loadOriginalFonts();
    await pump(tester, width: 1280);
    final header = tester.getRect(find.byType(BrandHeader));
    final hum = tester.getRect(find.ancestor(of: find.text('Humedad'), matching: find.byType(AppCard)).first);
    final gate = tester.getRect(find.ancestor(of: find.textContaining('Servomotor ·'), matching: find.byType(AppCard)).first);
    expect(header.left, hum.left);
    expect(header.right, gate.right);
    expect(header.bottom, lessThan(tester.getTopLeft(find.text('Monitoreo en Tiempo Real')).dy));

    await pump(tester);
    expect(tester.getRect(find.byType(BrandHeader)).width, 390 - 40);
  });

  testWidgets('007 FR-2.c 003 FR-2.b pill reads En línea / Sin conexión', (tester) async {
    await pump(tester);
    expect(find.text('Sin conexión'), findsOneWidget);
    expect(tester.widget<StatusPill>(find.byType(StatusPill)).dotColor, O.offDot);
    await connect(tester);
    expect(find.text('En línea'), findsOneWidget);
    expect(tester.widget<StatusPill>(find.byType(StatusPill)).dotColor, O.okDot);
  });

  testWidgets('007 FR-2.c 003 FR-2.c tapping the pill shows Conexión', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(StatusPill));
    expect(goTo, [3]);
  });

  testWidgets('007 FR-2.c 003 FR-3.b Fresco / Agradable / Caluroso', (tester) async {
    await pump(tester);
    for (final (t, label) in [('17.9', 'Fresco'), ('18', 'Agradable'), ('26', 'Agradable'), ('26.1', 'Caluroso')]) {
      await msg(tester, TopicKey.temp, t);
      expect(find.text(label), findsOneWidget, reason: t);
    }
  });

  testWidgets('007 FR-2.c 003 FR-3.c Mín and Máx of the last 60 minutes with "°"', (tester) async {
    await pump(tester);
    now = DateTime(2026, 11, 20, 20, 30);
    await msg(tester, TopicKey.temp, '22.1');
    now = DateTime(2026, 11, 20, 21, 20);
    await msg(tester, TopicKey.temp, '23.0');
    now = DateTime(2026, 11, 20, 21, 31);
    await msg(tester, TopicKey.temp, '24.6');
    expect(find.text('Mín'), findsOneWidget);
    expect(find.text('23.0°'), findsOneWidget);
    expect(find.text('Máx'), findsOneWidget);
    expect(find.text('24.6°'), findsOneWidget);
  });

  testWidgets('007 FR-2.c 003 FR-3.d the line has a point per reading, oldest left, captioned', (tester) async {
    await pump(tester);
    for (final (m, v) in [(40, '22.0'), (10, '23.0'), (0, '24.0')]) {
      now = DateTime(2026, 11, 20, 21, 30).subtract(Duration(minutes: m));
      await msg(tester, TopicKey.temp, v);
    }
    final pts = tester.widget<Sparkline>(find.byType(Sparkline)).points;
    expect(pts, hasLength(3));
    expect(pts.first.dx, lessThan(pts[1].dx));
    expect(pts.last.dx, closeTo(1, 1e-9));
    expect(pts.first.dy, greaterThan(pts.last.dy)); // the coolest sits lowest (y grows down)
    expect(find.text('Hace 60 min'), findsOneWidget);
    expect(find.text('Ahora'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Temperatura')), findsWidgets);
  });

  testWidgets('007 FR-2.c 003 FR-3.e one reading draws no line', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.temp, '24.6');
    expect(tester.widget<Sparkline>(find.byType(Sparkline)).points, isEmpty);
  });

  testWidgets('007 FR-2.c 003 FR-3.a, FR-4.a, FR-5.a values with their units', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.temp, '24.6');
    await msg(tester, TopicKey.hum, '75.8');
    await msg(tester, TopicKey.dist, '31.6');
    expect(find.text('24.6'), findsOneWidget);
    expect(find.text('°C'), findsOneWidget);
    expect(find.text('75.8'), findsOneWidget);
    expect(find.text('%'), findsOneWidget);
    expect(find.text('32'), findsOneWidget);
    expect(find.text('cm'), findsOneWidget);
  });

  testWidgets('007 FR-2.c 003 FR-4.b the ring fills by humidity / 100, clamped', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.hum, '75.8');
    expect(tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator)).value, closeTo(0.758, 1e-9));
    await msg(tester, TopicKey.hum, '120');
    expect(tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator)).value, 1.0);
  });

  testWidgets('007 FR-2.c 003 FR-4.c Ambiente seco / Humedad normal / Ambiente húmedo', (tester) async {
    await pump(tester);
    for (final (h, label) in [('39.9', 'Ambiente seco'), ('40', 'Humedad normal'), ('70', 'Humedad normal'), ('70.1', 'Ambiente húmedo')]) {
      await msg(tester, TopicKey.hum, h);
      expect(find.text(label), findsOneWidget, reason: h);
    }
  });

  testWidgets('007 FR-2.c 003 FR-5.b the bar fills by distance / 100 cm, clamped', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.dist, '32');
    final bar = find.byType(AnimatedFractionallySizedBox);
    expect(tester.widget<AnimatedFractionallySizedBox>(bar).widthFactor, closeTo(0.32, 1e-9));
    await msg(tester, TopicKey.dist, '140');
    expect(tester.widget<AnimatedFractionallySizedBox>(bar).widthFactor, 1.0);
  });

  testWidgets('007 FR-2.c 003 FR-5.c the marker sits at the opening distance / 100 cm', (tester) async {
    await pump(tester);
    double at() {
      final track = tester.getRect(find.byKey(const ValueKey('dist-track')));
      return (tester.getCenter(find.byKey(const ValueKey('dist-marker'))).dx - track.left) / track.width;
    }

    expect(at(), closeTo(0.20, 0.01));
    await msg(tester, TopicKey.umbral, '35');
    expect(at(), closeTo(0.35, 0.01));
  });

  testWidgets('007 FR-2.c 003 FR-5.d 011 FR-7.f Objeto detectado below the opening distance', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.dist, '19');
    expect(find.text('Objeto detectado'), findsOneWidget);
    await msg(tester, TopicKey.dist, '20');
    expect(find.text('Sin obstáculos cerca'), findsOneWidget);
  });

  testWidgets('011 FR-7.f Original Panel: 25 cm at opening 25 cm is "Sin obstáculos cerca", 24 cm is "Objeto detectado"', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.umbral, '25');
    await msg(tester, TopicKey.dist, '25');
    expect(find.text('Sin obstáculos cerca'), findsOneWidget);
    await msg(tester, TopicKey.dist, '24');
    expect(find.text('Objeto detectado'), findsOneWidget);
  });

  testWidgets('007 FR-2.d 004 FR-7.a gate card: Compuerta, Servomotor · angle, state pill', (tester) async {
    await pump(tester);
    await scrollTo(tester, find.text('Detalle'));
    expect(find.text('Compuerta'), findsOneWidget);
    expect(find.text('Servomotor · —'), findsOneWidget);
    await msg(tester, TopicKey.angulo, '90');
    await msg(tester, TopicKey.estado, 'abierta');
    expect(find.text('Servomotor · 90°'), findsOneWidget);
    expect(find.text('Abierta'), findsOneWidget);
    await msg(tester, TopicKey.estado, 'cerrada');
    expect(find.text('Cerrada'), findsOneWidget);
  });

  testWidgets('007 FR-2.d 004 FR-7.b Detalle shows the Compuerta tab', (tester) async {
    await pump(tester);
    await scrollTo(tester, find.text('Detalle'));
    await tester.tap(find.text('Detalle'));
    expect(goTo, [2]);
  });

  testWidgets('007 FR-2.d 004 FR-2.a, FR-2.f 011 FR-7.e Automático selected with its Panel hint', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.umbral, '25');
    await scrollTo(tester, find.text('Detalle'));
    final seg = tester.widget<PillSegmented<GateMode>>(find.byType(PillSegmented<GateMode>));
    expect(seg.options.map((o) => o.$2), ['Automático', 'Manual']);
    expect(seg.selected, GateMode.auto);
    expect(find.text('Compuerta se abre automáticamente a menos de 25 cm.'), findsOneWidget);
    expect(find.text('Abrir'), findsNothing); // 004 FR-2.e
  });

  testWidgets('007 FR-2.d 004 FR-2.d, FR-2.g 011 FR-7.e Manual shows Abrir / Cerrar and its hint, no automatic sentence', (tester) async {
    await pump(tester);
    await connect(tester);
    await msg(tester, TopicKey.modo, 'manual');
    await scrollTo(tester, find.text('Detalle'));
    expect(find.text('Control manual desde la app.'), findsOneWidget);
    expect(find.textContaining('se abre automáticamente'), findsNothing);
    expect(find.text('Abrir'), findsOneWidget);
    await tester.tap(find.text('Abrir'));
    await tester.pump();
    expect(published.last, (store.topicSet.full(TopicKey.set), 'abrir', false));
    await msg(tester, TopicKey.estado, 'abierta');
    expect(find.text('Cerrar'), findsOneWidget);
    store.dispose();
  });

  testWidgets('007 FR-2.d 004 FR-2.h disconnected disables the mode and the action button', (tester) async {
    await pump(tester);
    await msg(tester, TopicKey.modo, 'manual');
    await scrollTo(tester, find.text('Detalle'));
    expect(tester.widget<PillSegmented<GateMode>>(find.byType(PillSegmented<GateMode>)).onChanged, isNull);
    final button = find.ancestor(of: find.text('Abrir'), matching: find.bySubtype<ButtonStyleButton>());
    expect(tester.widget<ButtonStyleButton>(button).onPressed, isNull);
  });

  testWidgets('004 FR-3.c original Panel gate card shows "! sin respuesta" after 5 s', (tester) async {
    await pump(tester);
    await connect(tester);
    await msg(tester, TopicKey.modo, 'manual');
    await scrollTo(tester, find.text('Detalle'));
    await tester.tap(find.text('Abrir'));
    await tester.pump(gateReplyWait);
    expect(find.text('! sin respuesta'), findsOneWidget);
    expect(find.text('Control manual desde la app.'), findsNothing);
  });

  testWidgets('007 FR-2.c 001 FR-3.c Panel targets meet 44×44', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await connect(tester);
    await msg(tester, TopicKey.modo, 'manual');
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}

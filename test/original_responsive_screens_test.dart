import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart';
import 'package:climanet/store.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'original_responsive_shell_test.dart' show pumpOriginal, tab;

Rect cardOf(WidgetTester tester, Finder f) =>
    tester.getRect(find.ancestor(of: f, matching: find.byType(AppCard)).first);

/// The Panel's dark temperature hero (not an `AppCard`).
Rect hero(WidgetTester tester) => tester.getRect(find
    .ancestor(
      of: find.text('Hace 60 min'),
      matching: find.byWidgetPredicate((w) => w is Container && (w.decoration as BoxDecoration?)?.color == O.primary),
    )
    .first);

/// Panel blocks top to bottom in today's order: hero, Humedad, Compuerta card, Estilo.
List<Rect> panelBlocks(WidgetTester tester) => [
      hero(tester),
      cardOf(tester, find.text('Humedad')),
      cardOf(tester, find.textContaining('Servomotor ·')),
      cardOf(tester, find.text('Estilo')),
    ];

/// A temperature twice and a humidity through the store, so the sparkline and both history charts draw.
Future<void> seed(WidgetTester tester, ClimaStore s) async {
  s.onMessage(s.topicSet.full(TopicKey.temp), '24.6');
  s.onMessage(s.topicSet.full(TopicKey.temp), '24.8');
  s.onMessage(s.topicSet.full(TopicKey.hum), '55');
  await tester.pump();
}

/// Historial blocks top to bottom in today's order: range, tiles, Temperatura chart, Humedad chart.
List<Rect> historialBlocks(WidgetTester tester) => [
      tester.getRect(find.text('Última hora')),
      cardOf(tester, find.text('Mensajes recibidos')),
      cardOf(tester, find.byType(AxisChart).first),
      cardOf(tester, find.byType(AxisChart).last),
    ];

/// Compuerta blocks top to bottom in today's order: estado, mode, distancia, actividad, its list.
List<Rect> compuertaBlocks(WidgetTester tester) => [
      cardOf(tester, find.text('Estado actual')),
      cardOf(tester, find.text('Automático')),
      cardOf(tester, find.text('Distancia de apertura')),
      tester.getRect(find.text('Actividad reciente')),
      cardOf(tester, find.text('Sin actividad reciente')),
    ];

/// Conexión blocks: the connection card, SERVIDOR's header and card, TÓPICOS' header.
List<Rect> conexionBlocks(WidgetTester tester) => [
      cardOf(tester, find.text('Desconectado')),
      tester.getRect(find.text('SERVIDOR')),
      cardOf(tester, find.text('Broker')),
      tester.getRect(find.text('TÓPICOS')),
    ];

Future<void> openEditor(WidgetTester tester, double w) async {
  await pumpOriginal(tester, w);
  await tab(tester, 'Conexión');
  await tester.tap(find.text('Editar'));
  await tester.pumpAndSettle();
  expect(find.text('Tópicos MQTT'), findsOneWidget);
}

void main() {
  testWidgets('010 FR-3.a compact and medium: the Original Panel is one column in today\'s order', (tester) async {
    for (final w in [390.0, 768.0, 899.0]) {
      await pumpOriginal(tester, w);
      final b = panelBlocks(tester);
      for (var i = 1; i < b.length; i++) {
        expect(b[i].top, greaterThan(b[i - 1].bottom), reason: '$w block $i');
        expect(b[i].left, b[0].left, reason: '$w block $i');
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-3.b expanded: the Original Panel header across, hero and pair left, gate and Estilo right', (tester) async {
    for (final w in [900.0, 1280.0, 1920.0]) {
      await pumpOriginal(tester, w);
      final [h, hum, gate, estilo] = panelBlocks(tester);
      expect(gate.top, h.top, reason: '$w');
      expect(gate.left, greaterThan(h.right), reason: '$w');
      expect(gate.left - h.right, 12, reason: '$w gap');
      expect(hum.top, greaterThan(h.bottom), reason: '$w');
      expect(hum.left, h.left, reason: '$w');
      expect(cardOf(tester, find.text('Distancia')).right, h.right, reason: '$w pair spans the left column');
      expect(estilo.top, greaterThan(gate.bottom), reason: '$w');
      expect(estilo.left, gate.left, reason: '$w');
      final title = tester.getRect(find.text('Monitoreo en Tiempo Real'));
      expect(title.bottom, lessThan(h.top), reason: '$w');
      final pill = tester.getRect(find.text('Sin conexión'));
      expect(pill.left, greaterThan(h.right), reason: '$w header row across both columns');
      expect(pill.right, lessThanOrEqualTo(gate.right), reason: '$w');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-2.f the Original screen scrolls from outside the content width', (tester) async {
    await pumpOriginal(tester, 1920, height: 400);
    final before = tester.getRect(find.text('Monitoreo en Tiempo Real')).top;
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.hover(const Offset(1880, 200)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 300)));
    await tester.pump();
    expect(tester.getRect(find.text('Monitoreo en Tiempo Real')).top, lessThan(before));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-3.a compact and medium: Original Historial is one column in today\'s order', (tester) async {
    for (final w in [390.0, 768.0]) {
      await seed(tester, await pumpOriginal(tester, w));
      await tab(tester, 'Historial');
      final b = historialBlocks(tester);
      for (var i = 1; i < b.length; i++) {
        expect(b[i].top, greaterThan(b[i - 1].bottom), reason: '$w block $i');
      }
      expect(b[3].left, b[1].left, reason: '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-3.c expanded: Original Historial range and tiles across, the two charts side by side', (tester) async {
    for (final w in [1280.0, 1920.0]) {
      await seed(tester, await pumpOriginal(tester, w));
      await tab(tester, 'Historial');
      final [range, tiles, temp, hum] = historialBlocks(tester);
      expect(hum.top, temp.top, reason: '$w');
      expect(hum.left - temp.right, 12, reason: '$w');
      expect(tiles.bottom, lessThan(temp.top), reason: '$w');
      expect(range.bottom, lessThan(tiles.top), reason: '$w');
      expect(tiles.left, temp.left, reason: '$w tiles start with the left column');
      expect(cardOf(tester, find.text('Aperturas de compuerta')).right, hum.right, reason: '$w tiles end with the right column');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-4.a compact: Original history charts 106 high, the sparkline 64', (tester) async {
    final s = await pumpOriginal(tester, 390);
    await seed(tester, s);
    expect(tester.getSize(find.byType(Sparkline)).height, 64);
    await tab(tester, 'Historial');
    for (final e in find.byType(AxisChart).evaluate()) {
      expect(e.size!.height, 106);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-4.b medium and expanded: taller with their width, at most 1.5×', (tester) async {
    for (final w in [768.0, 900.0, 1280.0]) {
      await seed(tester, await pumpOriginal(tester, w));
      final spark = tester.getSize(find.byType(Sparkline));
      expect(spark.height, closeTo(64 * (spark.width / 314).clamp(1, 1.5), 0.01), reason: '$w sparkline');
      await tab(tester, 'Historial');
      final chart = tester.getSize(find.byType(AxisChart).first);
      final plot = chart.width - 30;
      expect(chart.height, closeTo(106 * (plot / 288).clamp(1, 1.5), 0.01), reason: '$w chart');
      if (w == 768) {
        expect(chart.height, 159);
        expect(spark.height, 96);
      }
      if (w == 900) expect(chart.height, inExclusiveRange(106, 159));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-3.a compact and medium: Original Compuerta is one column in today\'s order', (tester) async {
    for (final w in [390.0, 768.0]) {
      await pumpOriginal(tester, w);
      await tab(tester, 'Compuerta');
      final b = compuertaBlocks(tester);
      for (var i = 1; i < b.length; i++) {
        expect(b[i].top, greaterThan(b[i - 1].bottom), reason: '$w block $i');
      }
      expect(b[2].left, b[0].left, reason: '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-3.d expanded: Original Compuerta estado and mode left, distancia and actividad right', (tester) async {
    for (final w in [1280.0, 1920.0]) {
      await pumpOriginal(tester, w);
      await tab(tester, 'Compuerta');
      final [estado, mode, dist, act, list] = compuertaBlocks(tester);
      expect(dist.top, estado.top, reason: '$w');
      expect(dist.left - estado.right, 12, reason: '$w');
      expect(mode.top, greaterThan(estado.bottom), reason: '$w');
      expect(mode.left, estado.left, reason: '$w');
      expect(act.top, greaterThan(dist.bottom), reason: '$w');
      expect(act.left, greaterThan(estado.right), reason: '$w');
      expect(list.top, greaterThan(act.bottom), reason: '$w');
      expect(list.left, dist.left, reason: '$w');
      expect(tester.getRect(find.text('Servomotor controlado por distancia')).bottom, lessThan(estado.top), reason: '$w title across');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-4.c the barrier scene: card width on a phone, at most 360 and centred from medium', (tester) async {
    await pumpOriginal(tester, 390);
    await tab(tester, 'Compuerta');
    var card = cardOf(tester, find.byType(GateArm));
    // The scene is the drawing's box inside the `GateArm` widget.
    Rect scene() => tester.getRect(find.descendant(of: find.byType(GateArm), matching: find.byType(Container)).first);
    var arm = scene();
    expect(arm.width, card.width - 34); // 16 padding + 1 border a side
    await tester.pumpWidget(const SizedBox());
    for (final w in [768.0, 1280.0, 1920.0]) {
      await pumpOriginal(tester, w);
      await tab(tester, 'Compuerta');
      card = cardOf(tester, find.byType(GateArm));
      arm = scene();
      expect(arm.width, 360, reason: '$w');
      expect(arm.center.dx, closeTo(card.center.dx, 0.01), reason: '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-3.a compact and medium: Original Conexión is one column in today\'s order', (tester) async {
    for (final w in [390.0, 768.0]) {
      await pumpOriginal(tester, w);
      await tab(tester, 'Conexión');
      final [card, servidor, fields, topicos] = conexionBlocks(tester);
      expect(servidor.top, greaterThan(card.bottom), reason: '$w');
      expect(topicos.top, greaterThan(fields.bottom), reason: '$w');
      expect(fields.left, card.left, reason: '$w');
      expect(topicos.left, servidor.left, reason: '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-3.e expanded: Original Conexión card and SERVIDOR left, TÓPICOS right; no Transporte or Ruta', (tester) async {
    for (final w in [1280.0, 1920.0]) {
      await pumpOriginal(tester, w);
      await tab(tester, 'Conexión');
      final [card, servidor, fields, topicos] = conexionBlocks(tester);
      expect(servidor.top, greaterThan(card.bottom), reason: '$w');
      expect(fields.left, card.left, reason: '$w');
      expect(fields.right, card.right, reason: '$w');
      expect(topicos.left, greaterThan(card.right), reason: '$w');
      expect(topicos.top, lessThan(card.top + 44), reason: '$w TÓPICOS starts the right column');
      expect(tester.getRect(find.text('El mismo broker que usa la estación')).bottom, lessThan(card.top), reason: '$w');
      expect(find.text('Transporte'), findsNothing);
      expect(find.text('Ruta'), findsNothing);
      for (final f in ['Broker', 'Puerto', 'Client ID']) {
        expect(find.text(f), findsOneWidget, reason: f);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-3.f the Original topic editor: one column, at most 720 wide and centred from medium', (tester) async {
    await openEditor(tester, 390);
    var col = cardOf(tester, find.text('Prefijo base'));
    expect(col.left, 20);
    expect(col.width, 390 - 40);
    await tester.pumpWidget(const SizedBox());
    for (final w in [768.0, 1280.0, 1920.0]) {
      await openEditor(tester, w);
      col = cardOf(tester, find.text('Prefijo base'));
      expect(col.width, 720, reason: '$w');
      expect(col.center.dx, w / 2, reason: '$w');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-3.g the editor bottom bar spans the window, its content the column width', (tester) async {
    Rect save() => tester.getRect(find.ancestor(of: find.text('Guardar y resuscribir'), matching: find.byType(FilledButton)));
    Rect restore() => tester.getRect(find.ancestor(of: find.text('Restaurar'), matching: find.byType(OutlinedButton)));
    Rect bar() => tester.getRect(find
        .ancestor(of: find.text('Restaurar'), matching: find.byWidgetPredicate((w) => w is Container && w.decoration != null))
        .first);
    await openEditor(tester, 390);
    expect(bar().width, 390);
    expect(restore().left, 20);
    expect(save().right, 370);
    await tester.pumpWidget(const SizedBox());
    for (final w in [768.0, 1920.0]) {
      await openEditor(tester, w);
      final col = cardOf(tester, find.text('Prefijo base'));
      expect(bar().width, w, reason: '$w');
      expect(restore().left, col.left, reason: '$w');
      expect(save().right, col.right, reason: '$w');
      expect(save().right - restore().left, 720, reason: '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-4.d Original titles, card labels and the temperature draw at one size at 390 and 1920', (tester) async {
    Future<List<double>> heights(double w) async {
      final s = await pumpOriginal(tester, w);
      await seed(tester, s);
      final r = [
        tester.getRect(find.text('Monitoreo en Tiempo Real')).height,
        tester.getRect(find.text('Humedad')).height,
        tester.getRect(find.text('24.8')).height,
        tester.getRect(find.text('Mín').first).height,
      ];
      await tab(tester, 'Conexión');
      r.add(tester.getRect(find.text('Broker')).height);
      r.add(tester.getRect(find.text('SERVIDOR')).height);
      await tester.pumpWidget(const SizedBox());
      return r;
    }

    expect(await heights(1920), await heights(390));
  });

  testWidgets('010 FR-4.e at 130 % text, every Original screen and the editor at 390, 768, 1280, 1920 has no overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final w in [390.0, 768.0, 1280.0, 1920.0]) {
      final s = await pumpOriginal(tester, w);
      final now = DateTime.now();
      for (var k = 0; k < 24 * 6; k++) {
        s.history.add(now.subtract(Duration(minutes: 10 * k)), temp: 23 - k / 100, hum: 74 - k / 20, counted: true);
      }
      for (final (k, p) in [
        (TopicKey.temp, '-12.5'),
        (TopicKey.hum, '100'),
        (TopicKey.dist, '400'),
        (TopicKey.modo, 'manual'),
        (TopicKey.angulo, '180'),
        (TopicKey.estado, 'Abierto'),
        (TopicKey.estado, 'Cerrado'),
        (TopicKey.estado, 'Abierto'),
      ]) {
        s.onMessage(s.topicSet.full(k), p);
      }
      await tester.pump();
      expect(MediaQuery.textScalerOf(tester.element(find.text('Monitoreo en Tiempo Real'))).scale(10), closeTo(13, 1e-9));
      expect(tester.takeException(), isNull, reason: 'Panel at $w');
      for (final t in ['Historial', 'Compuerta', 'Conexión']) {
        await tab(tester, t);
        expect(tester.takeException(), isNull, reason: '$t at $w');
      }
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'topic editor at $w');
      await tester.pumpWidget(const SizedBox());
    }
  });
}

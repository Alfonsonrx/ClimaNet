import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart';
import 'package:climanet/store.dart';
import 'package:climanet/topics.dart';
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
      final title = tester.getRect(find.text('Panel en vivo'));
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
    final before = tester.getRect(find.text('Panel en vivo')).top;
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.hover(const Offset(1880, 200)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 300)));
    await tester.pump();
    expect(tester.getRect(find.text('Panel en vivo')).top, lessThan(before));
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
}

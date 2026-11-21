import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'original_responsive_shell_test.dart' show pumpOriginal;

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
}

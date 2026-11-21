import 'package:climanet/history.dart';
import 'package:climanet/original/widgets.dart';
import 'package:climanet/widgets.dart' show TermNav;
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'original_fonts.dart';
import 'responsive_shell_test.dart' show pumpApp, resize;

const _heights = {390: 844.0, 768: 1024.0, 1280: 800.0, 1920: 1080.0};

/// The whole app in the Original style at [width] (plan §5), with the bundled fonts.
Future<ClimaStore> pumpOriginal(WidgetTester tester, double width, {double? height}) async {
  await loadOriginalFonts();
  return pumpApp(tester, width, height: height ?? _heights[width.round()] ?? 844, style: AppStyle.original);
}

/// Taps [label] on the bottom bar or the rail, whichever is shown.
Future<void> tab(WidgetTester tester, String label) async {
  final nav = find.byWidgetPredicate((w) => w is NavigationBar || w is NavigationRail);
  await tester.tap(find.descendant(of: nav, matching: find.text(label)));
  await tester.pump();
}

/// The Conexión connection card: as wide as the screen's content.
Rect card(WidgetTester tester) =>
    tester.getRect(find.ancestor(of: find.text('Desconectado'), matching: find.byType(AppCard)).first);

void main() {
  testWidgets('010 FR-1.a the Original picks the class by width: bar below 600, rail from 600', (tester) async {
    for (final (w, rail) in [(390.0, false), (599.0, false), (600.0, true), (899.0, true), (900.0, true), (1920.0, true)]) {
      await pumpOriginal(tester, w);
      expect(find.byType(NavigationRail), rail ? findsOneWidget : findsNothing, reason: '$w');
      expect(find.byType(NavigationBar), rail ? findsNothing : findsOneWidget, reason: '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-1.b the Original lays out a width the same on every target platform', (tester) async {
    Future<List<Object>> shape(double w) async {
      await pumpOriginal(tester, w);
      await tab(tester, 'Conexión');
      final r = <Object>[find.byType(NavigationRail).evaluate().length, card(tester)];
      await tester.pumpWidget(const SizedBox());
      return r;
    }

    for (final w in [390.0, 768.0, 1280.0]) {
      final want = await shape(w);
      for (final p in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = p;
        expect(await shape(w), want, reason: '$p at $w');
        debugDefaultTargetPlatformOverride = null;
      }
    }
  });

  testWidgets('010 FR-2.a compact: the Original bottom bar, content the width less 20 px a side', (tester) async {
    await pumpOriginal(tester, 390);
    final bar = tester.getRect(find.byType(NavigationBar));
    expect(bar.bottom, 844);
    expect(bar.width, 390);
    await tab(tester, 'Conexión');
    expect(card(tester).left, 20);
    expect(card(tester).width, 390 - 40);
    await tester.pumpWidget(const SizedBox());
    await pumpOriginal(tester, 600);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-2.b medium and expanded: the Original tabs as a rail on the left, the full height', (tester) async {
    for (final w in [600.0, 768.0, 1280.0, 1920.0]) {
      await pumpOriginal(tester, w);
      final rail = tester.getRect(find.byType(OriginalRail));
      final h = _heights[w.round()] ?? 844;
      expect(rail.left, 0, reason: '$w');
      expect(rail.top, 0, reason: '$w');
      expect(rail.height, h, reason: '$w');
      expect(rail.width, 80, reason: '$w');
      expect(find.byType(NavigationBar), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-2.b a rail tab switches the Original screen', (tester) async {
    await pumpOriginal(tester, 1280);
    await tab(tester, 'Conexión');
    expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex, 3);
    expect(find.text('Conexión MQTT'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-2.d medium: Original content at most 720 wide, centred right of the rail', (tester) async {
    await pumpOriginal(tester, 899);
    await tab(tester, 'Conexión');
    expect(card(tester).width, 720);
    expect(card(tester).center.dx, 80 + (899 - 80) / 2);
    await tester.pumpWidget(const SizedBox());
    await pumpOriginal(tester, 700);
    await tab(tester, 'Conexión');
    expect(card(tester).width, 700 - 80 - 40);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-2.e expanded: Original content at most 1200 wide, centred right of the rail', (tester) async {
    await pumpOriginal(tester, 1920);
    await tab(tester, 'Conexión');
    final wide = tester.getRect(find.ancestor(of: find.text('Conexión MQTT'), matching: find.byType(SizedBox)).first);
    expect(wide.width, 1200);
    expect(wide.center.dx, 80 + (1920 - 80) / 2);
    await tester.pumpWidget(const SizedBox());
    await pumpOriginal(tester, 1280);
    await tab(tester, 'Conexión');
    expect(tester.getRect(find.ancestor(of: find.text('Conexión MQTT'), matching: find.byType(SizedBox)).first).width,
        1280 - 80 - 40);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-1.c, 010 FR-1.d resizing the Original 390 → 768 → 1280 → 1920 → 390 keeps tab, range, field and editor', (tester) async {
    await pumpOriginal(tester, 390);
    await tab(tester, 'Historial');
    await tester.tap(find.text('7 días'));
    await tester.pump();
    await tab(tester, 'Conexión');
    Finder broker() => find.descendant(of: find.byType(IndexedStack), matching: find.byType(TextField)).first;
    await tester.enterText(broker(), 'b2.example.com');
    await tester.pump();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    final prefix = find.byKey(const ValueKey('field-prefix'));
    await tester.enterText(prefix, 'casa/');
    await tester.pump();
    for (final w in [768.0, 1280.0, 1920.0, 390.0]) {
      await resize(tester, w);
      expect(tester.takeException(), isNull, reason: '$w');
      expect(find.text('Tópicos MQTT'), findsOneWidget, reason: '$w');
      expect(tester.widget<TextField>(prefix).controller!.text, 'casa/', reason: '$w');
      expect(find.textContaining('sin guardar'), findsOneWidget, reason: '$w');
    }
    await tester.tap(find.text('‹ Conexión'));
    await tester.pumpAndSettle();
    for (final w in [768.0, 1280.0, 1920.0, 390.0]) {
      await resize(tester, w);
      expect(tester.takeException(), isNull, reason: '$w');
      expect(find.byType(NavigationRail), w < 600 ? findsNothing : findsOneWidget, reason: '$w');
      expect(find.text('Conexión MQTT'), findsOneWidget, reason: '$w tab kept');
      expect(tester.widget<TextField>(broker()).controller!.text, 'b2.example.com', reason: '$w');
      final c = card(tester), topicos = tester.getRect(find.text('TÓPICOS'));
      expect(topicos.left > c.right, w >= 900, reason: 'two columns only from 900, at $w');
    }
    await tab(tester, 'Historial');
    expect(tester.widget<PillSegmented<HistRange>>(find.byType(PillSegmented<HistRange>)).selected, HistRange.d7);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-1.e switching style at 1280 shows the new style\'s wide layout on the same tab', (tester) async {
    await loadOriginalFonts();
    final store = await pumpApp(tester, 1280, height: 800);
    await tester.tap(find.text('COMPUERTA'));
    await tester.pump();
    store.setStyle(AppStyle.original);
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex, 2);
    expect(find.byType(TermNav), findsNothing);
    final estado = tester.getRect(find.ancestor(of: find.text('Estado actual'), matching: find.byType(AppCard)).first);
    final dist = tester.getRect(find.ancestor(of: find.text('Distancia de apertura'), matching: find.byType(AppCard)).first);
    expect(dist.top, estado.top, reason: 'two columns');
    store.setStyle(AppStyle.tech);
    await tester.pumpAndSettle();
    final nav = tester.widget<TermNav>(find.byType(TermNav));
    expect(nav.axis, Axis.vertical);
    expect(nav.index, 2);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}

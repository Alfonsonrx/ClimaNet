import 'package:climanet/main.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/screens/compuerta.dart';
import 'package:climanet/screens/conexion.dart';
import 'package:climanet/screens/historial.dart';
import 'package:climanet/screens/panel.dart';
import 'package:climanet/store.dart';
import 'package:climanet/top_bar.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _sizes = {390: 844.0, 768: 1024.0, 1280: 800.0, 1920: 1080.0};

/// The Tech app as `main()` builds it, with recording closures (plan §5), on [tab].
Future<ClimaStore> pumpApp(WidgetTester tester, double width, {int tab = 0}) async {
  tester.view.physicalSize = Size(width, _sizes[width.round()] ?? 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = ClimaStore(
    publish: (_, _, _) {},
    connect: (_) {},
    disconnect: () {},
    saveSettings: (_) {},
    settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
  )
    ..registerReadings()
    ..registerGate();
  await tester.pumpWidget(ClimaApp(
    store: store,
    top: (i, goTo) => TopBar(store: store, index: i, goTo: goTo),
    screens: (goTo) => [
      PanelScreen(store: store, goTo: goTo, gateBox: GateBox(store: store, goTo: goTo)),
      HistorialScreen(store: store),
      CompuertaScreen(store: store),
      ConexionScreen(store: store),
    ],
  ));
  if (tab != 0) {
    await tester.tap(find.text(const ['PANEL', 'HISTORIAL', 'COMPUERTA', 'CONEXIÓN'][tab]));
    await tester.pump();
  }
  return store;
}

Rect box(WidgetTester tester, String legend) =>
    tester.getRect(find.ancestor(of: find.text(legend), matching: find.byType(TermBox)).first);

/// Legends top to bottom, all at one x (009 FR-3.a).
void expectOneColumn(WidgetTester tester, List<String> legends, String at) {
  final rects = [for (final l in legends) box(tester, l)];
  for (var i = 1; i < rects.length; i++) {
    expect(rects[i].top, greaterThan(rects[i - 1].bottom), reason: '${legends[i]} under ${legends[i - 1]} at $at');
    expect(rects[i].left, rects[0].left, reason: '${legends[i]} at $at');
  }
}

void expectSideBySide(WidgetTester tester, String left, String right) {
  final l = box(tester, left), r = box(tester, right);
  expect(r.top, l.top, reason: '$left and $right share a top');
  expect(r.left, greaterThan(l.right), reason: '$right right of $left');
}

void expectUnder(WidgetTester tester, String upper, String lower) {
  final u = box(tester, upper), d = box(tester, lower);
  expect(d.top, greaterThan(u.bottom), reason: '$lower under $upper');
  expect(d.left, u.left, reason: '$lower in the column of $upper');
}

void main() {
  testWidgets('009 FR-3.a Panel at 390 and 768: one column in today\'s order', (tester) async {
    for (final w in [390.0, 768.0]) {
      await pumpApp(tester, w);
      expectOneColumn(tester, ['[01] TEMPERATURA', '[02] HUMEDAD', '[04] COMPUERTA', '[05] RX_LOG', '[06] ESTILO'], '$w');
      expect(box(tester, '[03] DISTANCIA').top, box(tester, '[02] HUMEDAD').top);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-3.b Panel at 1280 and 1920: [01] and [02]/[03] left, [04] [05] [06] right, title across', (tester) async {
    for (final w in [1280.0, 1920.0]) {
      await pumpApp(tester, w);
      expectSideBySide(tester, '[01] TEMPERATURA', '[04] COMPUERTA');
      expectUnder(tester, '[01] TEMPERATURA', '[02] HUMEDAD');
      expect(box(tester, '[03] DISTANCIA').top, box(tester, '[02] HUMEDAD').top);
      expect(box(tester, '[03] DISTANCIA').right, lessThan(box(tester, '[04] COMPUERTA').left));
      expectUnder(tester, '[04] COMPUERTA', '[05] RX_LOG');
      expectUnder(tester, '[05] RX_LOG', '[06] ESTILO');
      final rx = tester.getRect(find.textContaining('msg #'));
      expect(rx.bottom, lessThan(box(tester, '[01] TEMPERATURA').top));
      expect(rx.left, box(tester, '[01] TEMPERATURA').left);
      await tester.pumpWidget(const SizedBox());
    }
  });
}

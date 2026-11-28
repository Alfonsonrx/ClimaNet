import 'dart:math';

import 'package:climanet/layout.dart';
import 'package:climanet/history.dart';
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
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The bundled JetBrains Mono instead of the test font (12 px a glyph), so text sizes are real (FR-4.e).
Future<void> loadMono() async {
  final f = FontLoader('JetBrainsMono');
  for (final w in ['Regular', 'Medium', 'Bold']) {
    f.addFont(rootBundle.load('assets/fonts/JetBrainsMono-$w.ttf'));
  }
  await f.load();
}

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
      expect(tester.getRect(find.byType(Image)).left, box(tester, '[01] TEMPERATURA').left);
      await tester.pumpWidget(const SizedBox());
    }
  });

  void fillDay(ClimaStore store) {
    final now = DateTime.now();
    for (var k = 0; k < 24 * 6; k++) {
      store.history.add(now.subtract(Duration(minutes: 10 * k)), temp: 23 - k / 100, hum: 74 - k / 20, counted: true);
    }
    store.onMessage('climanet/temperatura', '23'); // a reading notifies, as on the wire
  }

  // Scale of the history chart drawn in [i]-th FitChart: drawn width over natural width.
  double chartScale(WidgetTester tester, int i) {
    final c = find.descendant(of: find.byType(FitChart).at(i), matching: find.byType(Column)).first;
    return tester.getRect(c).width / tester.getSize(c).width;
  }

  testWidgets('009 FR-3.a Historial at 390 and 768: one column in today\'s order', (tester) async {
    for (final w in [390.0, 768.0]) {
      await pumpApp(tester, w, tab: 1);
      expectOneColumn(tester, ['[TEMP] °C', '[HUM] %', '[RESUMEN]'], '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-3.c Historial at 1280 and 1920: [TEMP] left, [HUM] right, [RESUMEN] across under both', (tester) async {
    for (final w in [1280.0, 1920.0]) {
      await pumpApp(tester, w, tab: 1);
      expectSideBySide(tester, '[TEMP] °C', '[HUM] %');
      final temp = box(tester, '[TEMP] °C'), hum = box(tester, '[HUM] %'), sum = box(tester, '[RESUMEN]');
      expect(sum.top, greaterThan(temp.bottom));
      expect(sum.top, greaterThan(hum.bottom));
      expect(sum.left, temp.left);
      expect(sum.right, hum.right);
      final seg = tester.getRect(find.byType(Segmented<HistRange>));
      expect(seg.left, temp.left);
      expect(seg.right, hum.right);
      expect(seg.bottom, lessThan(temp.top));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-4.a Historial at 390: charts at most their natural size, inside their box', (tester) async {
    fillDay(await pumpApp(tester, 390, tab: 1));
    await tester.pump();
    for (final (i, legend) in ['[TEMP] °C', '[HUM] %'].indexed) {
      expect(chartScale(tester, i), lessThanOrEqualTo(1));
      expect(tester.getRect(find.byType(FitChart).at(i)).right, lessThanOrEqualTo(box(tester, legend).right));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-4.b Historial charts grow to their box width, at most 1.5×', (tester) async {
    // The test font draws 12 px a glyph (JetBrains Mono ~7.2), so the chart's natural width here is
    // larger than on a device; the rule checked is the bullet's: min(1.5, box width / natural).
    for (final w in [768.0, 1920.0]) {
      fillDay(await pumpApp(tester, w, tab: 1));
      await tester.pump();
      for (final (i, legend) in ['[TEMP] °C', '[HUM] %'].indexed) {
        final c = find.descendant(of: find.byType(FitChart).at(i), matching: find.byType(Column)).first;
        final room = tester.getSize(find.byType(FitChart).at(i)).width;
        final s = chartScale(tester, i);
        expect(s, greaterThan(1), reason: '$legend at $w');
        expect(s, closeTo(min(1.5, room / tester.getSize(c).width), 1e-9), reason: '$legend at $w');
        expect(tester.getRect(c).right, lessThanOrEqualTo(box(tester, legend).right));
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-4.a, FR-4.b the Panel sparkline is a FitChart: natural at 390, larger at 768', (tester) async {
    for (final (w, grows) in [(390.0, false), (768.0, true)]) {
      final store = await pumpApp(tester, w);
      final now = DateTime.now();
      for (var m = 59; m >= 0; m -= 2) {
        store.lastHour.add((now.subtract(Duration(minutes: m)), 20 + m % 5));
      }
      store.onMessage('climanet/temperatura', '21'); // a reading notifies, as on the wire
      await tester.pump();
      final c = find.descendant(of: find.byType(FitChart), matching: find.byType(Text)).first;
      final s = tester.getRect(c).width / tester.getSize(c).width;
      expect(s, grows ? greaterThan(1) : lessThanOrEqualTo(1), reason: '$w');
      expect(s, lessThanOrEqualTo(1.5));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-3.a Compuerta at 390 and 768: one column in today\'s order', (tester) async {
    for (final w in [390.0, 768.0]) {
      await pumpApp(tester, w, tab: 2);
      expectOneColumn(tester, ['[SERVO] estado', '[MODO]', '[UMBRAL]', '[EVENTOS]'], '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-3.d Compuerta at 1280 and 1920: [SERVO] [MODO] left, [UMBRAL] [EVENTOS] right, title across', (tester) async {
    for (final w in [1280.0, 1920.0]) {
      await pumpApp(tester, w, tab: 2);
      expectSideBySide(tester, '[SERVO] estado', '[UMBRAL]');
      expectUnder(tester, '[SERVO] estado', '[MODO]');
      expectUnder(tester, '[UMBRAL]', '[EVENTOS]');
      final title = tester.getRect(find.descendant(of: find.byType(IndexedStack), matching: find.text('COMPUERTA')));
      expect(title.bottom, lessThan(box(tester, '[SERVO] estado').top));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-3.a Conexión at 390 and 768: one column in today\'s order', (tester) async {
    for (final w in [390.0, 768.0]) {
      await pumpApp(tester, w, tab: 3);
      expectOneColumn(tester, ['[ESTADO]', '[CONFIG]', '[TERMINAL]'], '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-3.e Conexión at 1280 and 1920: [ESTADO] [CONFIG] left, [TERMINAL] right, title across', (tester) async {
    for (final w in [1280.0, 1920.0]) {
      await pumpApp(tester, w, tab: 3);
      expectSideBySide(tester, '[ESTADO]', '[TERMINAL]');
      expectUnder(tester, '[ESTADO]', '[CONFIG]');
      expect(tester.getRect(find.text('CONEXIÓN_MQTT')).bottom, lessThan(box(tester, '[ESTADO]').top));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-4.d [TERMINAL] shows the newest 20 lines at expanded, 10 below', (tester) async {
    for (final (w, n) in [(1280.0, 20), (768.0, 10), (390.0, 10)]) {
      final store = await pumpApp(tester, w, tab: 3);
      for (var i = 0; i < 60; i++) {
        store.onSubscribed('x${i.toString().padLeft(2, '0')}');
      }
      await tester.pump();
      Finder line(int i) => find.textContaining('x${i.toString().padLeft(2, '0')}', findRichText: true);
      for (var i = 0; i < 60; i++) {
        expect(line(i), i >= 60 - n ? findsOneWidget : findsNothing, reason: 'line $i at $w');
      }
      expect(tester.getRect(line(59)).top, greaterThan(tester.getRect(line(60 - n)).top));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-3.f the topic editor: one column, at most 720 wide and centred from medium up', (tester) async {
    for (final (w, width) in [(1920.0, 720.0), (768.0, 720.0), (390.0, 358.0)]) {
      await pumpApp(tester, w, tab: 3);
      await tester.tap(find.bySemanticsLabel('Editar tópicos'));
      await tester.pumpAndSettle();
      final prefix = box(tester, '[PREFIX]');
      expect(prefix.width, width, reason: '$w');
      expect(prefix.center.dx, w / 2, reason: '$w');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-4.c labels and hero numbers draw at one size at 390 and 1920', (tester) async {
    await tester.runAsync(loadMono);
    Future<List<double>> heights(double w) async {
      final store = await pumpApp(tester, w);
      store.onMessage('climanet/temperatura', '21.5');
      store.onMessage('climanet/humedad', '55');
      await tester.pump();
      final r = [
        tester.getRect(find.textContaining('21.5', findRichText: true).first).height,
        tester.getRect(find.textContaining('55.0', findRichText: true).first).height,
        tester.getRect(find.text('[01] TEMPERATURA')).height,
      ];
      await tester.tap(find.text('CONEXIÓN'));
      await tester.pump();
      r.add(tester.getRect(find.text('broker')).height);
      r.add(tester.getRect(find.text('[CONFIG]')).height);
      await tester.pumpWidget(const SizedBox());
      return r;
    }

    expect(await heights(1920), await heights(390));
  });

  testWidgets('009 FR-4.e at 130 % text, every Tech screen at 390, 768, 1280 and 1920 has no overflow', (tester) async {
    await tester.runAsync(loadMono);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final w in [390.0, 768.0, 1280.0, 1920.0]) {
      final store = await pumpApp(tester, w);
      fillDay(store);
      for (final (t, p) in [('temperatura', '-12.5'), ('humedad', '100'), ('distancia', '400'), ('estado', 'Abierto'), ('compuerta/modo', 'manual'), ('angulo', '180')]) {
        store.onMessage('climanet/$t', p);
      }
      for (var i = 0; i < 30; i++) {
        store.onSubscribed('climanet/un/topico/bastante/largo/$i');
      }
      await tester.pump();
      expect(MediaQuery.textScalerOf(tester.element(find.byType(TermNav))).scale(10), closeTo(13, 1e-9));
      expect(tester.takeException(), isNull, reason: 'Panel at $w');
      for (final tab in ['HISTORIAL', 'COMPUERTA', 'CONEXIÓN']) {
        await tester.tap(find.text(tab));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$tab at $w');
      }
      await tester.tap(find.bySemanticsLabel('Editar tópicos'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'topic editor at $w');
      await tester.pumpWidget(const SizedBox());
    }
  });
}

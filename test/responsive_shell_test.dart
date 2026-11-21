import 'package:climanet/main.dart';
import 'package:climanet/original/compuerta.dart' as o;
import 'package:climanet/original/conexion.dart' as o;
import 'package:climanet/original/historial.dart' as o;
import 'package:climanet/original/panel.dart' as o;
import 'package:climanet/persist.dart';
import 'package:climanet/screens/compuerta.dart';
import 'package:climanet/screens/conexion.dart';
import 'package:climanet/screens/historial.dart';
import 'package:climanet/screens/panel.dart';
import 'package:climanet/store.dart';
import 'package:climanet/top_bar.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The whole app as `main()` builds it, with recording closures (plan §5).
Future<ClimaStore> pumpApp(WidgetTester tester, double width, {double height = 844, AppStyle style = AppStyle.tech}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = ClimaStore(
    publish: (_, _, _) {},
    connect: (_) {},
    disconnect: () {},
    saveSettings: (_) {},
    settings: Settings(broker: 'b.example.com', port: 1883, clientId: 'c', style: style),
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
    originalScreens: (goTo) => [
      o.PanelScreen(store: store, goTo: goTo),
      o.HistorialScreen(store: store),
      o.CompuertaScreen(store: store),
      o.ConexionScreen(store: store),
    ],
  ));
  return store;
}

Future<void> resize(WidgetTester tester, double width, {double height = 844}) async {
  tester.view.physicalSize = Size(width, height);
  await tester.pump();
}

TermNav nav(WidgetTester tester) => tester.widget<TermNav>(find.byType(TermNav));
Rect box(WidgetTester tester, String legend) =>
    tester.getRect(find.ancestor(of: find.text(legend), matching: find.byType(TermBox)).first);

void main() {
  testWidgets('009 FR-2.a compact: the bottom bar, content the width less 16 px a side', (tester) async {
    await pumpApp(tester, 390);
    expect(nav(tester).axis, Axis.horizontal);
    final bar = tester.getRect(find.byType(TermNav));
    expect(bar.bottom, 844);
    expect(bar.width, 390);
    await tester.tap(find.text('CONEXIÓN'));
    await tester.pump();
    expect(box(tester, '[CONFIG]').width, 390 - 32);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-2.b medium and expanded: the tabs as a rail on the left, under the top bar', (tester) async {
    for (final w in [600.0, 768.0, 899.0, 900.0, 1280.0]) {
      await pumpApp(tester, w);
      expect(nav(tester).axis, Axis.vertical, reason: '$w');
      final rail = tester.getRect(find.byType(TermNav));
      expect(rail.left, 0);
      expect(rail.width, 88);
      expect(rail.top, tester.getRect(find.byType(TopBar)).bottom, reason: '$w');
      expect(find.byType(TermNav), findsOneWidget);
    }
    await pumpApp(tester, 599);
    expect(nav(tester).axis, Axis.horizontal);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-2.b a rail tab switches the screen', (tester) async {
    await pumpApp(tester, 1280);
    await tester.tap(find.text('CONEXIÓN'));
    await tester.pump();
    expect(nav(tester).index, 3);
    expect(find.text('CONEXIÓN_MQTT'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-2.f the top bar spans the window at every class', (tester) async {
    for (final w in [390.0, 768.0, 1920.0]) {
      await pumpApp(tester, w);
      final top = tester.getRect(find.byType(TopBar));
      expect(top.left, 0, reason: '$w');
      expect(top.width, w, reason: '$w');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-2.h Original keeps the 480 px column and its bottom bar at 1920; Tech gets the rail', (tester) async {
    await pumpApp(tester, 1920, height: 1080, style: AppStyle.original);
    expect(tester.getSize(find.byType(Scaffold)).width, 480);
    expect(tester.getCenter(find.byType(Scaffold)).dx, 960);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(TermNav), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, 1920, height: 1080);
    expect(nav(tester).axis, Axis.vertical);
    expect(tester.getSize(find.byType(Scaffold)).width, 1920);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-1.b a width lays out the same on every target platform', (tester) async {
    Future<List<Object>> shape(double w) async {
      await pumpApp(tester, w);
      final r = [nav(tester).axis, tester.getRect(find.byType(TermNav)), tester.getRect(find.byType(TopBar)), box(tester, '[01] TEMPERATURA')];
      await tester.pumpWidget(const SizedBox());
      return r;
    }

    for (final w in [390.0, 768.0, 1280.0]) {
      final expected = await shape(w);
      for (final p in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = p;
        final got = await shape(w);
        debugDefaultTargetPlatformOverride = null;
        expect(got, expected, reason: '$p at $w');
      }
    }
  });

  testWidgets('009 FR-1.c, FR-1.d resizing 390 → 768 → 1280 → 1920 → 390 lays out each class and keeps tab, range and fields', (tester) async {
    await pumpApp(tester, 390);
    await tester.tap(find.text('HISTORIAL'));
    await tester.pump();
    await tester.tap(find.text('7D'));
    await tester.pump();
    await tester.tap(find.text('CONEXIÓN'));
    await tester.pump();
    Finder broker() => find.descendant(of: find.byType(IndexedStack), matching: find.byType(TextField)).first;
    await tester.enterText(broker(), 'b2.example.com');
    await tester.pump();
    for (final w in [768.0, 1280.0, 1920.0, 390.0]) {
      await resize(tester, w);
      expect(tester.takeException(), isNull, reason: '$w');
      expect(nav(tester).axis, w < 600 ? Axis.horizontal : Axis.vertical, reason: '$w');
      expect(nav(tester).index, 3, reason: '$w');
      expect(find.text('CONEXIÓN_MQTT'), findsOneWidget, reason: '$w');
      expect(tester.widget<TextField>(broker()).controller!.text, 'b2.example.com', reason: '$w');
      final estado = box(tester, '[ESTADO]'), terminal = box(tester, '[TERMINAL]');
      expect(terminal.top == estado.top, w >= 900, reason: 'two columns only from 900, at $w');
    }
    await tester.tap(find.text('HISTORIAL'));
    await tester.pump();
    expect(find.text('[7D]'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-1.d resizing keeps an open topic editor and its edits', (tester) async {
    await pumpApp(tester, 390);
    await tester.tap(find.text('CONEXIÓN'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Editar tópicos'));
    await tester.pumpAndSettle();
    final prefix = find.byKey(const ValueKey('field-prefix'));
    await tester.enterText(prefix, 'casa/');
    await tester.pump();
    for (final w in [768.0, 1280.0, 1920.0, 390.0]) {
      await resize(tester, w);
      expect(tester.takeException(), isNull, reason: '$w');
      expect(find.text('TOPICS.CONF'), findsOneWidget, reason: '$w');
      expect(tester.widget<TextField>(prefix).controller!.text, 'casa/', reason: '$w');
      expect(find.textContaining('sin guardar'), findsOneWidget, reason: '$w');
    }
    await tester.pumpWidget(const SizedBox());
  });
}

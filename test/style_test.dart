import 'dart:io';

import 'package:climanet/main.dart';
import 'package:climanet/original/panel.dart' as o;
import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart' show PillSegmented;
import 'package:climanet/screens/panel.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/blobs.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ClimaStore _store(List<Settings> saves, List<Settings> connects) => ClimaStore(
      publish: (_, _, _) {},
      connect: connects.add,
      disconnect: () {},
      saveSettings: saves.add,
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
    );

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync());
  tearDown(() => dir.deleteSync(recursive: true));

  test('007 FR-1.b fresh settings → tech', () {
    expect(loadSettings(Blobs(dir), web: false).style, AppStyle.tech);
    expect(const Settings(broker: 'b', port: 1, clientId: 'c').style, AppStyle.tech);
  });

  test('007 FR-1.e saved original is restored; a file without style → tech', () {
    saveSettings(Blobs(dir), const Settings(broker: 'b', port: 1, clientId: 'c', style: AppStyle.original), web: false);
    expect(loadSettings(Blobs(dir), web: false).style, AppStyle.original);
    File('${dir.path}/settings.json').writeAsStringSync('{"broker":"b","port":1,"clientId":"c"}');
    final s = loadSettings(Blobs(dir), web: false);
    expect(s.style, AppStyle.tech);
    expect(s.broker, 'b');
    File('${dir.path}/settings.json').writeAsStringSync('{"broker":"b","port":1,"clientId":"c","style":"neon"}');
    expect(loadSettings(Blobs(dir), web: false).style, AppStyle.tech);
  });

  test('007 FR-1.e setStyle saves the style and notifies', () {
    final saves = <Settings>[];
    final store = _store(saves, []);
    var n = 0;
    store.addListener(() => n++);
    store.setStyle(AppStyle.original);
    expect(store.settings.style, AppStyle.original);
    expect(saves.single.style, AppStyle.original);
    expect(saves.single.broker, 'b.example.com');
    expect(n, 1);
  });

  test('007 FR-1.e connectWith keeps the style', () {
    final saves = <Settings>[];
    final connects = <Settings>[];
    final store = _store(saves, connects)..setStyle(AppStyle.original);
    store.connectWith('x.example.com', '1884', 'id');
    expect(saves.last.style, AppStyle.original);
    expect(connects.single.style, AppStyle.original);
  });

  Future<ClimaStore> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = _store([], []);
    await tester.pumpWidget(ClimaApp(store: store, top: (i, _) => Text('TOP $i')));
    return store;
  }

  List<String> navLabels(WidgetTester tester) => [
        for (final d in tester.widget<NavigationBar>(find.byType(NavigationBar)).destinations)
          (d as NavigationDestination).label,
      ];

  testWidgets('007 FR-1.c picking a style redraws the app in it', (tester) async {
    final store = await pumpApp(tester);
    expect(find.byType(TermNav), findsOneWidget);
    expect(find.text('TOP 0'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    store.setStyle(AppStyle.original);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300)); // the theme animates
    expect(find.byType(TermNav), findsNothing);
    expect(find.text('TOP 0'), findsNothing);
    expect(navLabels(tester), ['Panel', 'Historial', 'Compuerta', 'Conexión']);
    expect(Theme.of(tester.element(find.byType(NavigationBar))).brightness, Brightness.light);

    store.setStyle(AppStyle.tech);
    await tester.pump();
    expect(find.byType(TermNav), findsOneWidget);
    expect(find.text('TOP 0'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('007 FR-2.a 001 FR-2.a original bottom bar: four tabs, current highlighted', (tester) async {
    final store = await pumpApp(tester);
    store.setStyle(AppStyle.original);
    await tester.pump();
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    await tester.tap(find.text('Compuerta').last);
    await tester.pump();
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);
  });

  testWidgets('007 FR-1.d a switch keeps the tab, the connection and the data', (tester) async {
    final store = await pumpApp(tester);
    store
      ..registerReadings()
      ..registerGate()
      ..onConnected();
    store
      ..onMessage(store.topicSet.full(TopicKey.temp), '24.6')
      ..onMessage(store.topicSet.full(TopicKey.estado), 'Abierto');
    await tester.tap(find.text('COMPUERTA'));
    await tester.pump();
    final history = store.history;

    store.setStyle(AppStyle.original);
    await tester.pump();
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);
    expect(store.conn, ConnState.connected);
    expect(store.temp, 24.6);
    expect(store.gateOpen, isTrue);
    expect(store.history, same(history));

    store.setStyle(AppStyle.tech);
    await tester.pump();
    expect(tester.widget<TermNav>(find.byType(TermNav)).index, 2);
    expect(find.text('TOP 2'), findsOneWidget);
  });

  testWidgets('007 FR-1.a the style choice is the last box of both Panels', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = _store([], []);
    final scroll = find.byType(Scrollable).first;

    await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      home: Scaffold(body: PanelScreen(store: store, goTo: (_) {})),
    ));
    await tester.scrollUntilVisible(find.text('[06] ESTILO'), 200, scrollable: scroll);
    final seg = tester.widget<Segmented<AppStyle>>(find.byType(Segmented<AppStyle>));
    expect(seg.options.map((o) => o.$2), ['TECH', 'ORIGINAL']);
    expect(seg.selected, AppStyle.tech);
    expect(tester.getTopLeft(find.text('[06] ESTILO')).dy, greaterThan(tester.getTopLeft(find.text('[05] RX_LOG')).dy));
    await tester.tap(find.text('ORIGINAL'));
    await tester.pump();
    expect(store.settings.style, AppStyle.original);

    await tester.pumpWidget(MaterialApp(
      theme: originalTheme(),
      home: Scaffold(body: o.PanelScreen(store: store, goTo: (_) {})),
    ));
    await tester.scrollUntilVisible(find.text('Estilo'), 200, scrollable: scroll);
    final pill = tester.widget<PillSegmented<AppStyle>>(find.byType(PillSegmented<AppStyle>));
    expect(pill.options.map((o) => o.$2), ['Tech', 'Original']);
    expect(pill.selected, AppStyle.original);
    expect(tester.getTopLeft(find.text('Estilo')).dy, greaterThan(tester.getTopLeft(find.text('Detalle')).dy));
    await tester.tap(find.text('Tech'));
    await tester.pump();
    expect(store.settings.style, AppStyle.tech);
  });
}

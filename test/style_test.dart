import 'dart:io';

import 'package:climanet/main.dart';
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
    expect(loadSettings(dir).style, AppStyle.tech);
    expect(const Settings(broker: 'b', port: 1, clientId: 'c').style, AppStyle.tech);
  });

  test('007 FR-1.e saved original is restored; a file without style → tech', () {
    saveSettings(dir, const Settings(broker: 'b', port: 1, clientId: 'c', style: AppStyle.original));
    expect(loadSettings(dir).style, AppStyle.original);
    File('${dir.path}/settings.json').writeAsStringSync('{"broker":"b","port":1,"clientId":"c"}');
    final s = loadSettings(dir);
    expect(s.style, AppStyle.tech);
    expect(s.broker, 'b');
    File('${dir.path}/settings.json').writeAsStringSync('{"broker":"b","port":1,"clientId":"c","style":"neon"}');
    expect(loadSettings(dir).style, AppStyle.tech);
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
}

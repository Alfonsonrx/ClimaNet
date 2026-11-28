import 'package:climanet/main.dart';
import 'package:climanet/original/compuerta.dart' as o;
import 'package:climanet/original/conexion.dart' as o;
import 'package:climanet/original/historial.dart' as o;
import 'package:climanet/original/panel.dart' as o;
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'original_fonts.dart';
import 'original_responsive_shell_test.dart' show tab;

Future<ClimaStore> _pumpApp(WidgetTester tester, {List<Settings>? connects}) async {
  await loadOriginalFonts();
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = ClimaStore(
    publish: (_, _, _) {},
    connect: (s) => connects?.add(s),
    disconnect: () {},
    saveSettings: (_) {},
    settings: Settings(broker: 'b.example.com', port: 1883, clientId: 'c', style: AppStyle.original),
  )
    ..registerReadings()
    ..registerGate();
  await tester.pumpWidget(ClimaApp(
    store: store,
    originalScreens: (goTo) => [
      o.PanelScreen(store: store, goTo: goTo),
      o.HistorialScreen(store: store),
      o.CompuertaScreen(store: store),
      o.ConexionScreen(store: store),
    ],
  ));
  return store;
}

/// Broker, Puerto, Client ID on the Original Conexión.
Finder _field(int i) => find.descendant(of: find.byType(IndexedStack), matching: find.byType(TextField)).at(i);

void main() {
  testWidgets('010 FR-5.a Original: a pointing hand over what can be tapped, the plain arrow elsewhere', (tester) async {
    await _pumpApp(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    Future<MouseCursor> over(Finder f) async {
      await mouse.moveTo(tester.getCenter(f));
      await tester.pump();
      return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
    }

    expect(await over(find.text('Monitoreo en Tiempo Real')), SystemMouseCursors.basic);
    expect(await over(find.descendant(of: find.byType(NavigationRail), matching: find.text('Historial'))),
        SystemMouseCursors.click, reason: 'a rail tab');
    expect(await over(find.text('Tech')), SystemMouseCursors.click, reason: 'a pill option');
    expect(await over(find.bySemanticsLabel('Sin conexión')), SystemMouseCursors.click, reason: 'the status pill');
    expect(await over(find.text('Detalle')), SystemMouseCursors.click, reason: 'the Panel gate link');
    await tab(tester, 'Historial');
    expect(await over(find.text('7 días')), SystemMouseCursors.click, reason: 'a range pill');
    await tab(tester, 'Conexión');
    expect(await over(find.text('Conectar')), SystemMouseCursors.click);
    expect(await over(find.text('Editar')), SystemMouseCursors.click, reason: 'the topics edit link');
    expect(await over(find.text('Conexión MQTT')), SystemMouseCursors.basic);
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(await over(find.text('‹ Conexión')), SystemMouseCursors.click, reason: 'the editor back link');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-5.a Original: the compact bottom bar tabs and the editor buttons point too', (tester) async {
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    Future<MouseCursor> over(Finder f) async {
      await mouse.moveTo(tester.getCenter(f));
      await tester.pump();
      return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
    }

    expect(await over(find.descendant(of: find.byType(NavigationBar), matching: find.text('Historial'))),
        SystemMouseCursors.click, reason: 'a bottom bar tab');
    await tab(tester, 'Conexión');
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(await over(find.text('Restaurar')), SystemMouseCursors.click, reason: 'an outlined button');
    await tester.enterText(find.byKey(const ValueKey('field-prefix')), 'casa/');
    await tester.pump();
    expect(await over(find.text('Guardar y resuscribir')), SystemMouseCursors.click, reason: 'a filled button');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-5.a Original: a disabled pill shows no pointing hand', (tester) async {
    await _pumpApp(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Manual'))); // disabled while disconnected (004)
    await tester.pump();
    expect(RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1), isNot(SystemMouseCursors.click));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-5.b Original: Enter in Broker, Puerto or Client ID connects as Conectar does', (tester) async {
    for (final i in [0, 1, 2]) {
      final connects = <Settings>[];
      await _pumpApp(tester, connects: connects);
      await tab(tester, 'Conexión');
      await tester.enterText(_field(0), 'b2.example.com');
      await tester.showKeyboard(_field(i));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(connects.single.broker, 'b2.example.com', reason: 'field $i');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('010 FR-5.b Original: Enter runs the same checks, an invalid port does not connect', (tester) async {
    final connects = <Settings>[];
    await _pumpApp(tester, connects: connects);
    await tab(tester, 'Conexión');
    await tester.enterText(_field(1), 'abc');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(connects, isEmpty);
    expect(find.text('Puerto inválido'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('010 FR-5.c Original: while connected or connecting, Enter leaves the connection as it is', (tester) async {
    for (final connecting in [false, true]) {
      final connects = <Settings>[];
      final store = await _pumpApp(tester, connects: connects);
      connecting ? store.onConnecting() : store.onConnected();
      final before = store.conn;
      await tab(tester, 'Conexión');
      await tester.enterText(_field(0), 'b2.example.com');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(connects, isEmpty, reason: 'connecting: $connecting');
      expect(store.conn, before);
      expect(store.settings.broker, 'b.example.com');
      await tester.pumpWidget(const SizedBox());
    }
  });
}

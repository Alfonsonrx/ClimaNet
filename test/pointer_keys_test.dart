import 'package:climanet/main.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/screens/compuerta.dart';
import 'package:climanet/screens/conexion.dart';
import 'package:climanet/screens/historial.dart';
import 'package:climanet/screens/panel.dart';
import 'package:climanet/store.dart';
import 'package:climanet/top_bar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ClimaStore> _pumpApp(WidgetTester tester, {List<Settings>? connects, Transport transport = Transport.tcp}) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = ClimaStore(
    publish: (_, _, _) {},
    connect: (s) => connects?.add(s),
    disconnect: () {},
    saveSettings: (_) {},
    settings: Settings(broker: 'b.example.com', port: 1883, clientId: 'c', transport: transport),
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
  return store;
}

Finder _field(int i) => find.descendant(of: find.byType(IndexedStack), matching: find.byType(TextField)).at(i);

void main() {
  testWidgets('009 FR-5.a a pointing hand over what can be tapped, the plain arrow elsewhere', (tester) async {
    await _pumpApp(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    Future<MouseCursor> over(Finder f) async {
      await mouse.moveTo(tester.getCenter(f));
      await tester.pump();
      return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;
    }

    expect(await over(find.text('PANEL_EN_VIVO')), SystemMouseCursors.basic);
    expect(await over(find.text('HISTORIAL')), SystemMouseCursors.click, reason: 'a rail tab');
    expect(await over(find.text('TECH')), SystemMouseCursors.click, reason: 'a Segmented option');
    expect(await over(find.text('detalle →')), SystemMouseCursors.click, reason: 'the Panel gate link');
    expect(await over(find.bySemanticsLabel('SIN CONEXIÓN')), SystemMouseCursors.click, reason: 'the top bar indicator');
    await tester.tap(find.text('CONEXIÓN'));
    await tester.pump();
    expect(await over(find.text('[ CONECTAR ]')), SystemMouseCursors.click);
    expect(await over(find.bySemanticsLabel('Editar tópicos')), SystemMouseCursors.click, reason: 'the topics row');
    expect(await over(find.text('CONEXIÓN_MQTT')), SystemMouseCursors.basic);
    await tester.tap(find.bySemanticsLabel('Editar tópicos'));
    await tester.pumpAndSettle();
    expect(await over(find.bySemanticsLabel('← MQTT')), SystemMouseCursors.click, reason: 'the topic editor back control');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-5.a a disabled control shows no pointing hand', (tester) async {
    await _pumpApp(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('MANUAL'))); // disabled while disconnected (004)
    await tester.pump();
    expect(RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1), isNot(SystemMouseCursors.click));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-5.b Enter in broker, puerto, ruta or client_id connects as [ CONECTAR ] does', (tester) async {
    for (final i in [0, 1, 2, 3]) {
      final connects = <Settings>[];
      await _pumpApp(tester, connects: connects, transport: Transport.wss);
      await tester.tap(find.text('CONEXIÓN'));
      await tester.pump();
      await tester.enterText(_field(0), 'b2.example.com');
      await tester.showKeyboard(_field(i));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(connects.single.broker, 'b2.example.com', reason: 'field $i');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('009 FR-5.b Enter runs the same checks: an invalid port does not connect', (tester) async {
    final connects = <Settings>[];
    await _pumpApp(tester, connects: connects);
    await tester.tap(find.text('CONEXIÓN'));
    await tester.pump();
    await tester.enterText(_field(1), 'abc');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(connects, isEmpty);
    expect(find.text('Puerto inválido'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('009 FR-5.c while connected, Enter leaves the connection as it is', (tester) async {
    final connects = <Settings>[];
    final store = await _pumpApp(tester, connects: connects);
    store.onConnected();
    await tester.tap(find.text('CONEXIÓN'));
    await tester.pump();
    await tester.enterText(_field(0), 'b2.example.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(connects, isEmpty);
    expect(store.conn, ConnState.connected);
    expect(store.settings.broker, 'b.example.com');
    await tester.pumpWidget(const SizedBox());
  });
}

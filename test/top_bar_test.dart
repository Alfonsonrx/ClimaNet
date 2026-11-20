import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/top_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _surface(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  late List<int> calls;
  late ClimaStore store;

  setUp(() {
    calls = [];
    store = ClimaStore(
      publish: (t, p, r) {},
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'x'),
    );
  });

  Widget host(int index) => MaterialApp(
        theme: appTheme(),
        home: Scaffold(
          body: TopBar(store: store, index: index, goTo: calls.add),
        ),
      );

  testWidgets('002 FR-6.a top bar shows climanet@arica: and the path of each screen', (tester) async {
    _surface(tester);
    const prompts = ['climanet@arica:~\$', 'climanet@arica:~/historial\$', 'climanet@arica:~/compuerta\$', 'climanet@arica:~/mqtt\$'];
    for (final (i, prompt) in prompts.indexed) {
      await tester.pumpWidget(host(i));
      expect(find.textContaining(prompt, findRichText: true), findsOneWidget, reason: 'index $i');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('002 FR-6.b disconnected shows SIN CONEXIÓN in red, connected shows EN LÍNEA in green', (tester) async {
    _surface(tester);
    await tester.pumpWidget(host(0));
    final off = tester.widget<Text>(find.text('SIN CONEXIÓN'));
    expect(off.style?.color, C.red);
    expect(find.text('EN LÍNEA'), findsNothing);

    store.onConnecting();
    store.onConnected();
    await tester.pump();
    final on = tester.widget<Text>(find.text('EN LÍNEA'));
    expect(on.style?.color, C.green);
    expect(find.text('SIN CONEXIÓN'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('002 FR-6.c tapping the online indicator goes to the Conexión tab', (tester) async {
    _surface(tester);
    await tester.pumpWidget(host(0));
    await tester.tap(find.text('SIN CONEXIÓN'));
    await tester.pump();
    expect(calls, [3]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('001 FR-3.c the online indicator meets the iOS tap target guideline', (tester) async {
    _surface(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(0));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });
}

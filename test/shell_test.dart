import 'dart:io';

import 'package:climanet/main.dart';
import 'package:climanet/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _surface(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

class _Counter extends StatefulWidget {
  const _Counter();
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int n = 0;
  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: () => setState(() => n++), child: Text('n=$n'));
}

void main() {
  testWidgets('001 FR-1.a window title and task switcher label are ClimaNet', (tester) async {
    _surface(tester);
    await tester.pumpWidget(const ClimaApp());
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).title, 'ClimaNet');
  });

  test('001 FR-1.b Android launcher label is ClimaNet', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:label="ClimaNet"'));
  });

  test('001 FR-1.c bundled font families and files are declared and exist', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: Inter'));
    expect(pubspec, contains('family: SpaceGrotesk'));
    expect(pubspec, contains('family: JetBrainsMono'));
    final assets = RegExp(r'asset: (assets/fonts/\S+\.ttf)').allMatches(pubspec).map((m) => m[1]!).toList();
    expect(assets, hasLength(8));
    for (final a in assets) {
      expect(File(a).existsSync(), isTrue, reason: a);
    }
    expect(appTheme().textTheme.bodyMedium!.fontFamily, 'Inter');
  });

  testWidgets('001 FR-2.a bottom bar has the four tabs, Panel selected', (tester) async {
    _surface(tester);
    await tester.pumpWidget(const ClimaApp());
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final labels = bar.destinations.whereType<NavigationDestination>().map((d) => d.label).toList();
    expect(labels, ['Panel', 'Historial', 'Compuerta', 'Conexión']);
    expect(bar.selectedIndex, 0);
  });

  testWidgets('001 FR-2.b app starts on the Panel', (tester) async {
    _surface(tester);
    await tester.pumpWidget(const ClimaApp());
    expect(
      find.descendant(of: find.byType(IndexedStack), matching: find.text('Panel')),
      findsOneWidget,
    );
  });

  testWidgets('001 FR-2.c a link to another tab shows it and highlights it', (tester) async {
    _surface(tester);
    await tester.pumpWidget(MaterialApp(
      home: Shell(
        screens: (goTo) => [
          Center(child: TextButton(onPressed: () => goTo(3), child: const Text('ir'))),
          const SizedBox.shrink(),
          const SizedBox.shrink(),
          const Text('Conexión'),
        ],
      ),
    ));
    expect(find.descendant(of: find.byType(IndexedStack), matching: find.text('Conexión')), findsNothing);
    await tester.tap(find.text('ir'));
    await tester.pump();
    expect(find.descendant(of: find.byType(IndexedStack), matching: find.text('Conexión')), findsOneWidget);
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 3);
  });

  testWidgets('001 FR-2.d returning to a tab keeps its state', (tester) async {
    _surface(tester);
    await tester.pumpWidget(MaterialApp(
      home: Shell(
        screens: (goTo) => [
          const SizedBox.shrink(),
          const _Counter(),
          const SizedBox.shrink(),
          const SizedBox.shrink(),
        ],
      ),
    ));
    await tester.tap(find.text('Historial'));
    await tester.pump();
    await tester.tap(find.text('n=0'));
    await tester.pump();
    await tester.tap(find.text('n=1'));
    await tester.pump();
    await tester.tap(find.text('Panel'));
    await tester.pump();
    await tester.tap(find.text('Historial'));
    await tester.pump();
    expect(find.text('n=2'), findsOneWidget);
  });

  testWidgets('001 FR-3.a content is 480 px wide and centred on a wide window', (tester) async {
    _surface(tester, const Size(1200, 844));
    await tester.pumpWidget(const ClimaApp());
    expect(tester.getSize(find.byType(Scaffold)).width, 480);
    expect(tester.getCenter(find.byType(Scaffold)).dx, 600);
  });

  testWidgets('001 FR-3.b a screen taller than the space above the bar scrolls', (tester) async {
    _surface(tester);
    await tester.pumpWidget(MaterialApp(
      home: Shell(
        screens: (goTo) => [
          SingleChildScrollView(
            child: Column(children: const [Text('top'), SizedBox(height: 2000), Text('bottom')]),
          ),
          const SizedBox.shrink(),
          const SizedBox.shrink(),
          const SizedBox.shrink(),
        ],
      ),
    ));
    await tester.drag(find.text('top'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('bottom')).bottom, lessThanOrEqualTo(844));
  });

  testWidgets('001 FR-3.c tappable elements have at least a 44x44 touch area', (tester) async {
    _surface(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const ClimaApp());
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}

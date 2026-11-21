import 'dart:io';

import 'package:climanet/main.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/widgets.dart';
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
    await tester.pumpWidget(const SizedBox());
  });

  test('001 FR-1.b Android launcher label is ClimaNet', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:label="ClimaNet"'));
  });

  test('001 FR-1.d JetBrains Mono is bundled in 3 weights and is the Tech default family', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: JetBrainsMono'));
    expect(pubspec, contains('asset: assets/fonts/JetBrainsMono-Regular.ttf\n          weight: 400'));
    expect(pubspec, contains('asset: assets/fonts/JetBrainsMono-Medium.ttf\n          weight: 500'));
    expect(pubspec, contains('asset: assets/fonts/JetBrainsMono-Bold.ttf\n          weight: 700'));
    final assets = RegExp(r'asset: (assets/fonts/\S+\.ttf)').allMatches(pubspec).map((m) => m[1]!).toList();
    for (final a in assets) {
      expect(File(a).existsSync(), isTrue, reason: a);
    }
    expect(appTheme().textTheme.bodyMedium!.fontFamily, 'JetBrainsMono');
  });

  testWidgets('001 FR-2.e bottom bar has the four tabs, PANEL selected', (tester) async {
    _surface(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const ClimaApp());
    final bar = tester.widget<TermNav>(find.byType(TermNav));
    expect(find.text('PANEL'), findsOneWidget);
    expect(find.text('HISTORIAL'), findsOneWidget);
    expect(find.text('COMPUERTA'), findsOneWidget);
    expect(find.text('CONEXIÓN'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(bar.index, 0);
    expect(
      tester.getSemantics(find.bySemanticsLabel('PANEL')),
      matchesSemantics(label: 'PANEL', isButton: true, isSelected: true, hasSelectedState: true, isEnabled: true, hasEnabledState: true, hasTapAction: true),
    );
    for (final other in ['HISTORIAL', 'COMPUERTA', 'CONEXIÓN']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(other)),
        matchesSemantics(label: other, isButton: true, isSelected: false, hasSelectedState: true, isEnabled: true, hasEnabledState: true, hasTapAction: true),
      );
    }
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('001 FR-2.b app starts on the Panel', (tester) async {
    _surface(tester);
    await tester.pumpWidget(const ClimaApp());
    expect(
      find.descendant(of: find.byType(IndexedStack), matching: find.text('PANEL_EN_VIVO')),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('001 FR-2.c a link to another tab shows it and highlights it', (tester) async {
    _surface(tester);
    await tester.pumpWidget(MaterialApp(
      home: Shell(
        screens: (goTo) => [
          Center(child: TextButton(onPressed: () => goTo(3), child: const Text('ir'))),
          const SizedBox.shrink(),
          const SizedBox.shrink(),
          const Text('CONEXIÓN_MQTT'),
        ],
      ),
    ));
    expect(find.descendant(of: find.byType(IndexedStack), matching: find.text('CONEXIÓN_MQTT')), findsNothing);
    await tester.tap(find.text('ir'));
    await tester.pump();
    expect(find.descendant(of: find.byType(IndexedStack), matching: find.text('CONEXIÓN_MQTT')), findsOneWidget);
    expect(tester.widget<TermNav>(find.byType(TermNav)).index, 3);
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
    await tester.tap(find.text('HISTORIAL'));
    await tester.pump();
    await tester.tap(find.text('n=0'));
    await tester.pump();
    await tester.tap(find.text('n=1'));
    await tester.pump();
    await tester.tap(find.text('PANEL'));
    await tester.pump();
    await tester.tap(find.text('HISTORIAL'));
    await tester.pump();
    expect(find.text('n=2'), findsOneWidget);
  });

  testWidgets('001 FR-2.e top slot shows the widget for the current tab', (tester) async {
    _surface(tester);
    await tester.pumpWidget(MaterialApp(
      home: Shell(
        top: (i, _) => Text('top $i'),
        screens: (goTo) => List<Widget>.filled(4, const SizedBox.shrink()),
      ),
    ));
    expect(find.text('top 0'), findsOneWidget);
    await tester.tap(find.text('COMPUERTA'));
    await tester.pump();
    expect(find.text('top 2'), findsOneWidget);
    expect(find.text('top 0'), findsNothing);
  });

  testWidgets('001 FR-2.e a Shell without a top slot shows none', (tester) async {
    _surface(tester);
    await tester.pumpWidget(MaterialApp(
      home: Shell(screens: (goTo) => List<Widget>.filled(4, const SizedBox.shrink())),
    ));
    expect(find.textContaining('top'), findsNothing);
  });

  testWidgets('001 FR-3.a content is 480 px wide and centred on a wide window', (tester) async {
    // 009 replaces FR-3.a for Tech; the Original style keeps it at every width (009 FR-2.h, owner 2026-11-20).
    _surface(tester, const Size(1200, 844));
    await tester.pumpWidget(ClimaApp(
      store: ClimaStore(
        publish: (_, _, _) {},
        connect: (_) {},
        disconnect: () {},
        saveSettings: (_) {},
        settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c', style: AppStyle.original),
      ),
    ));
    expect(tester.getSize(find.byType(Scaffold)).width, 480);
    expect(tester.getCenter(find.byType(Scaffold)).dx, 600);
    await tester.pumpWidget(const SizedBox());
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
    await tester.pumpWidget(const SizedBox());
  });
}

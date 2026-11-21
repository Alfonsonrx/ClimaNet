import 'package:climanet/layout.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _surface(WidgetTester tester, double width, [double height = 800]) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _content = Key('content');

Future<void> _pumpBody(WidgetTester tester, double width, {EdgeInsets? padding}) async {
  _surface(tester, width);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: ScreenBody(
        padding: padding ?? const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(key: _content, children: [
          const SizedBox(height: 100),
          const SizedBox(height: 2000),
          const Text('end'),
        ]),
      ),
    ),
  ));
}

void main() {
  test('009 FR-1.a size class by width: compact < 600, medium 600–899, expanded ≥ 900', () {
    expect(sizeClassOf(0), SizeClass.compact);
    expect(sizeClassOf(599), SizeClass.compact);
    expect(sizeClassOf(599.9), SizeClass.compact);
    expect(sizeClassOf(600), SizeClass.medium);
    expect(sizeClassOf(899), SizeClass.medium);
    expect(sizeClassOf(900), SizeClass.expanded);
    expect(sizeClassOf(1920), SizeClass.expanded);
  });

  test('009 FR-2.a, FR-2.d, FR-2.e content cap per class: none, 720, 1200', () {
    expect(maxContentWidth(SizeClass.compact), isNull);
    expect(maxContentWidth(SizeClass.medium), 720);
    expect(maxContentWidth(SizeClass.expanded), 1200);
  });

  testWidgets('009 FR-2.a compact: content fills the width less 16 px a side', (tester) async {
    await _pumpBody(tester, 390);
    final r = tester.getRect(find.byKey(_content));
    expect(r.left, 16);
    expect(r.width, 390 - 32);
  });

  testWidgets('009 FR-2.d medium: content at most 720 wide, centred', (tester) async {
    await _pumpBody(tester, 899);
    final r = tester.getRect(find.byKey(_content));
    expect(r.width, 720);
    expect(r.center.dx, 899 / 2);
    await _pumpBody(tester, 700);
    expect(tester.getRect(find.byKey(_content)).width, 700 - 32);
  });

  testWidgets('009 FR-2.e expanded: content at most 1200 wide, centred', (tester) async {
    await _pumpBody(tester, 1280);
    expect(tester.getRect(find.byKey(_content)).width, 1200);
    expect(tester.getRect(find.byKey(_content)).center.dx, 640);
    await _pumpBody(tester, 1920);
    final r = tester.getRect(find.byKey(_content));
    expect(r.width, 1200);
    expect(r.center.dx, 960);
  });

  testWidgets('009 FR-2.g the mouse wheel scrolls from outside the content width', (tester) async {
    await _pumpBody(tester, 1920);
    final before = tester.getRect(find.byKey(_content)).top;
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.hover(const Offset(1880, 400)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 500)));
    await tester.pump();
    expect(tester.getRect(find.byKey(_content)).top, lessThan(before));
  });

  group('009 FitChart', () {
    const chart = Key('chart');
    // A 300 px wide drawing (20 glyphs of 15 px) in a box of [box] px, in a window of [window] px.
    Future<double> scaleIn(WidgetTester tester, double window, double box) async {
      _surface(tester, window);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: box, child: FitChart(child: Container(key: chart, width: 300, height: 40, color: const Color(0xFF000000)))),
          ),
        ),
      ));
      final r = tester.getRect(find.byKey(chart));
      expect(r.width, lessThanOrEqualTo(box + 0.01), reason: 'fits its box');
      return r.width / tester.getSize(find.byKey(chart)).width;
    }

    testWidgets('009 FR-4.a compact: natural size, shrunk only to fit', (tester) async {
      expect(await scaleIn(tester, 390, 360), 1);
      expect(await scaleIn(tester, 390, 150), closeTo(0.5, 1e-9));
    });

    testWidgets('009 FR-4.b medium and expanded: grows to the box width, at most 1.5×', (tester) async {
      for (final w in [768.0, 1920.0]) {
        expect(await scaleIn(tester, w, 360), closeTo(1.2, 1e-9), reason: '$w');
        expect(await scaleIn(tester, w, 600), closeTo(1.5, 1e-9), reason: '$w');
        expect(await scaleIn(tester, w, 150), closeTo(0.5, 1e-9), reason: '$w');
      }
    });
  });

  group('010 layout parameters', () {
    const original = EdgeInsets.fromLTRB(20, 22, 20, 12);

    testWidgets('010 FR-2.a ScreenBody takes the Original 20 px gutters on a phone', (tester) async {
      await _pumpBody(tester, 390, padding: original);
      final r = tester.getRect(find.byKey(_content));
      expect(r.left, 20);
      expect(r.top, 22);
      expect(r.width, 390 - 40);
    });

    testWidgets('010 FR-2.d, FR-2.e the caps hold with the Original gutters', (tester) async {
      await _pumpBody(tester, 899, padding: original);
      expect(tester.getRect(find.byKey(_content)).width, 720);
      await _pumpBody(tester, 700, padding: original);
      expect(tester.getRect(find.byKey(_content)).width, 700 - 40);
      await _pumpBody(tester, 1920, padding: original);
      expect(tester.getRect(find.byKey(_content)).width, 1200);
    });

    testWidgets('010 FR-2.e TwoColumns takes its gap from spacing', (tester) async {
      _surface(tester, 1280);
      const a = Key('a'), b = Key('b'), c = Key('c');
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1000,
            child: TwoColumns(
              spacing: 12,
              left: const [SizedBox(key: a, height: 50), SizedBox(key: c, height: 50)],
              right: const [SizedBox(key: b, height: 50)],
            ),
          ),
        ),
      ));
      expect(tester.getRect(find.byKey(b)).left - tester.getRect(find.byKey(a)).right, 12);
      expect(tester.getRect(find.byKey(c)).top - tester.getRect(find.byKey(a)).bottom, 12);
    });

    test('010 FR-4.b growFactor: width over reference, at least 1, at most 1.5', () {
      expect(growFactor(144, 288), 1);
      expect(growFactor(288 * 1.2, 288), closeTo(1.2, 1e-9));
      expect(growFactor(288 * 3, 288), 1.5);
      expect(FitChart.maxScale, 1.5);
    });
  });
}

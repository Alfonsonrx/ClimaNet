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

Future<void> _pumpBody(WidgetTester tester, double width) async {
  _surface(tester, width);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: ScreenBody(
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
}

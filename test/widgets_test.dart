import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/widgets.dart';

Future<void> pumpIn(WidgetTester tester, Widget child) => tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      home: Scaffold(body: Center(child: SizedBox(width: 350, child: child))),
    ));

Widget seg(ValueChanged<String>? onChanged) => Segmented<String>(
      options: const [('a', 'A'), ('b', 'B')],
      selected: 'a',
      onChanged: onChanged,
    );

double cursorOpacity(WidgetTester tester) => tester
    .widget<Opacity>(find.descendant(of: find.byType(Blink), matching: find.byType(Opacity)))
    .opacity;

void main() {
  testWidgets('001 FR-5.a tapping an unselected option selects it', (tester) async {
    final calls = <String>[];
    await pumpIn(tester, seg(calls.add));
    await tester.tap(find.text('A'));
    expect(calls, isEmpty);
    await tester.tap(find.text('B'));
    expect(calls, ['b']);
  });

  testWidgets('001 FR-5.b disabled control ignores taps', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIn(tester, seg(null));
    await tester.tap(find.text('B'));
    expect(tester.takeException(), isNull);
    final b = tester.getSemantics(find.bySemanticsLabel('B'));
    expect(b.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('001 FR-5.c options are buttons with selected state', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIn(tester, seg((_) {}));
    expect(
      tester.getSemantics(find.bySemanticsLabel('A')),
      matchesSemantics(
        label: 'A',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('B')),
      matchesSemantics(
        label: 'B',
        isButton: true,
        isSelected: false,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('001 FR-5.c options are reachable and activated from the keyboard', (tester) async {
    final calls = <String>[];
    await pumpIn(tester, seg(calls.add));
    bool bFocused() => Focus.of(tester.element(find.text('B'))).hasFocus;
    for (var i = 0; i < 4 && !bFocused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(bFocused(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(calls, ['b']);
  });

  testWidgets('001 FR-3.c tap targets are at least 44x44', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIn(
      tester,
      Column(mainAxisSize: MainAxisSize.min, children: [
        seg((_) {}),
        TermButton(label: 'x', onPressed: () {}),
      ]),
    );
    expect(find.text('B'), findsOneWidget);
    expect(find.text('x'), findsOneWidget);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('001 FR-6.a the title cursor blinks every 0.5 s', (tester) async {
    await pumpIn(tester, const TitleBlock(comment: 'c', title: 'T'));
    expect(find.text('_'), findsOneWidget);
    expect(cursorOpacity(tester), 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(cursorOpacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 500));
    expect(cursorOpacity(tester), 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('001 FR-6.b reduced motion keeps the cursor steadily visible', (tester) async {
    await pumpIn(
      tester,
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: TitleBlock(comment: 'c', title: 'T'),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(cursorOpacity(tester), 1);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('001 FR-6.a the blinking cursor is hidden from screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIn(tester, const TitleBlock(comment: 'c', title: 'PANEL_EN_VIVO'));
    expect(find.bySemanticsLabel('PANEL_EN_VIVO'), findsOneWidget);
    expect(find.bySemanticsLabel('_'), findsNothing);
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('widgets build', (tester) async {
    await pumpIn(
      tester,
      Column(mainAxisSize: MainAxisSize.min, children: [
        const TermBox(legend: '[X]', child: Text('box')),
        TermNav(index: 0, onTap: (_) {}),
      ]),
    );
    expect(find.text('[X]'), findsOneWidget);
    expect(find.text('box'), findsOneWidget);
    expect(find.text('PANEL'), findsOneWidget);
    expect(find.text('CONEXIÓN'), findsOneWidget);
  });

  group('009 rail', () {
    Future<void> pumpRail(WidgetTester tester, int index) => tester.pumpWidget(MaterialApp(
          theme: appTheme(),
          home: Scaffold(
            body: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TermNav(index: index, onTap: (_) {}, axis: Axis.vertical),
              const Expanded(child: SizedBox()),
            ]),
          ),
        ));

    BoxDecoration itemOf(WidgetTester tester, String label) => tester
        .widget<Container>(find.ancestor(of: find.text(label), matching: find.byType(Container)).first)
        .decoration! as BoxDecoration;

    testWidgets('009 FR-2.b vertical TermNav is an 88 px rail of four 64 px items, top to bottom', (tester) async {
      await pumpRail(tester, 0);
      expect(tester.getSize(find.byType(TermNav)).width, 88);
      final labels = ['PANEL', 'HISTORIAL', 'COMPUERTA', 'CONEXIÓN'];
      final rects = [for (final l in labels) tester.getRect(find.ancestor(of: find.text(l), matching: find.byType(Container)).first)];
      for (var i = 0; i < 4; i++) {
        expect(rects[i].height, 64);
        expect(rects[i].left, 0);
        if (i > 0) expect(rects[i].top, rects[i - 1].bottom);
      }
      expect(tester.getRect(find.byType(TermNav)).right, 88);
    });

    testWidgets('009 FR-2.c the current rail tab: glyph over label, green, navActive fill, 2 px green left bar', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRail(tester, 2);
      final on = itemOf(tester, 'COMPUERTA');
      expect(on.color, C.navActive);
      expect((on.border! as Border).left, const BorderSide(color: C.green, width: 2));
      expect(tester.getRect(find.text('═╬═')).bottom, lessThanOrEqualTo(tester.getRect(find.text('COMPUERTA')).top));
      expect(tester.getRect(find.text('═╬═')).center.dx, closeTo(tester.getRect(find.text('COMPUERTA')).center.dx, 0.5));
      expect(tester.widget<Text>(find.text('COMPUERTA')).style!.color, C.green);
      final off = itemOf(tester, 'PANEL');
      expect(off.color, isNull);
      expect((off.border! as Border).left.color, Colors.transparent);
      expect(tester.widget<Text>(find.text('PANEL')).style!.color, C.muted);
      expect(tester.getSemantics(find.bySemanticsLabel('COMPUERTA')), isSemantics(isSelected: true));
      expect(tester.getSemantics(find.bySemanticsLabel('PANEL')), isSemantics(isSelected: false));
      handle.dispose();
    });
  });
}

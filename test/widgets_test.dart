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
        const AppCard(child: Text('card')),
        const IconTile(icon: Icon(Icons.wifi), bg: C.navActive, fg: C.green),
        const TermBox(legend: '[X]', child: Text('box')),
        TermNav(index: 0, onTap: (_) {}),
      ]),
    );
    expect(find.text('card'), findsOneWidget);
    expect(find.text('[X]'), findsOneWidget);
    expect(find.text('box'), findsOneWidget);
    expect(find.text('PANEL'), findsOneWidget);
    expect(find.text('CONEXIÓN'), findsOneWidget);
  });
}

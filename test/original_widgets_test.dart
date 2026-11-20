import 'dart:io';

import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpIn(WidgetTester tester, Widget child) => tester.pumpWidget(MaterialApp(
      theme: originalTheme(),
      home: Scaffold(body: Center(child: SizedBox(width: 350, child: child))),
    ));

Widget seg(ValueChanged<String>? onChanged) => PillSegmented<String>(
      options: const [('a', 'A'), ('b', 'B')],
      selected: 'a',
      onChanged: onChanged,
    );

void main() {
  test('007 FR-2.a 001 FR-1.c Inter, Space Grotesk and JetBrains Mono ship with the app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final f in ['Inter', 'SpaceGrotesk', 'JetBrainsMono']) {
      expect(pubspec, contains('family: $f'));
    }
    final files = RegExp(r'asset: (assets/fonts/\S+\.ttf)').allMatches(pubspec).map((m) => m[1]!).toList();
    expect(files, hasLength(10));
    for (final f in files) {
      expect(File(f).existsSync(), isTrue, reason: f);
    }
    expect(originalTheme().textTheme.bodyMedium!.fontFamily, 'Inter');
  });

  test('007 FR-2.a 001 FR-4.d em dash for a missing value', () {
    expect(oDec1(null), '—');
    expect(oDec1(24.64), '24.6');
    expect(oDash, '—');
  });

  test('007 FR-2.a 001 FR-4.e Spanish weekday abbreviations', () {
    const expected = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    for (var i = 0; i < 7; i++) {
      // 2026-11-16 is a Monday.
      expect(oWeekday(DateTime(2026, 11, 16 + i)), expected[i]);
    }
  });

  testWidgets('007 FR-2.a 001 FR-5.a tapping an unselected option selects it', (tester) async {
    final calls = <String>[];
    await pumpIn(tester, seg(calls.add));
    await tester.tap(find.text('A'));
    expect(calls, isEmpty);
    await tester.tap(find.text('B'));
    expect(calls, ['b']);
  });

  testWidgets('007 FR-2.a 001 FR-5.b disabled control ignores taps', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIn(tester, seg(null));
    await tester.tap(find.text('B'));
    expect(tester.takeException(), isNull);
    final b = tester.getSemantics(find.bySemanticsLabel('B'));
    expect(b.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('007 FR-2.a 001 FR-5.c options are buttons with selected state', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIn(tester, seg((_) {}));
    for (final (label, selected) in [('A', true), ('B', false)]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        matchesSemantics(
          label: label,
          isButton: true,
          isSelected: selected,
          hasSelectedState: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('007 FR-2.a 001 FR-3.c tap targets are at least 44x44', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpIn(
      tester,
      Column(mainAxisSize: MainAxisSize.min, children: [
        seg((_) {}),
        StatusPill(dotColor: O.okDot, ringColor: O.okSoft, label: 'Conectado', onTap: () {}),
      ]),
    );
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('007 FR-2.a original widgets build', (tester) async {
    await pumpIn(
      tester,
      const Column(mainAxisSize: MainAxisSize.min, children: [
        AppCard(child: Text('card')),
        IconTile(icon: GateIcon(), bg: O.iconSoft, fg: O.primary),
        GateIcon(color: O.primary, size: 48),
      ]),
    );
    expect(find.text('card'), findsOneWidget);
    expect(find.byType(GateIcon), findsNWidgets(2));
  });
}

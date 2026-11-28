import 'dart:io';
import 'dart:math';

import 'package:climanet/original/theme.dart';
import 'package:climanet/original/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'original_fonts.dart';

Future<void> pumpIn(WidgetTester tester, Widget child) => tester.pumpWidget(MaterialApp(
      theme: originalTheme(),
      home: Scaffold(body: Center(child: SizedBox(width: 350, child: child))),
    ));

Widget seg(ValueChanged<String>? onChanged) => PillSegmented<String>(
      options: const [('a', 'A'), ('b', 'B')],
      selected: 'a',
      onChanged: onChanged,
    );

const logo = AssetImage('assets/images/santo_tomas.png');
const wordmark = AssetImage('assets/images/climanet.png');
const career = 'Ingeniería en Informática';
const campus = 'Sede Arica';
const pill = StatusPill(dotColor: O.offDot, ringColor: O.neutralSoft, label: 'Sin conexión');

/// The header alone at the width the app gives it in a [window] this wide (011 plan §5).
Future<void> pumpHeader(WidgetTester tester, double window, {double textScale = 1}) async {
  tester.view.physicalSize = Size(window, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await loadOriginalFonts();
  final width = window < 600 ? window - 40 : (window - 81 - 40).clamp(0.0, window < 900 ? 720.0 : 1200.0);
  await tester.pumpWidget(MaterialApp(
    theme: originalTheme(),
    home: Scaffold(
      body: Align(alignment: Alignment.topCenter, child: SizedBox(width: width, child: const BrandHeader(pill: pill))),
    ),
  ));
  expect(tester.takeException(), isNull);
  expect(MediaQuery.textScalerOf(tester.element(find.byType(BrandHeader))).scale(10), closeTo(10 * textScale, .001));
}

/// The tops of the visual lines that the characters [start] to [end] of a text are drawn on.
Set<double> lineTops(WidgetTester tester, Finder text, int start, int end) => {
      for (final box in tester
          .renderObject<RenderParagraph>(text)
          .getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: end)))
        box.top,
    };

void main() {
  testWidgets('011 FR-1.b the header draws only image files shipped with the app', (tester) async {
    await pumpHeader(tester, 390);
    final images = tester.widgetList<Image>(find.byType(Image)).map((i) => i.image).toList();
    expect(images, unorderedEquals(const [logo, wordmark]));
    for (final image in const [logo, wordmark]) {
      expect((await rootBundle.load(image.assetName)).lengthInBytes, greaterThan(0), reason: image.assetName);
    }
  });

  testWidgets('011 FR-1.c the marks are named to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHeader(tester, 390);
    for (final name in ['Santo Tomás Instituto Profesional', 'ClimaNet']) {
      expect(find.bySemanticsLabel(name), findsOneWidget);
      expect(tester.getSemantics(find.bySemanticsLabel(name)), matchesSemantics(label: name, isImage: true));
    }
    handle.dispose();
  });

  for (final window in [320.0, 390.0, 599.0, 600.0, 899.0, 900.0, 1280.0, 1920.0]) {
    testWidgets('011 FR-1.d the marks keep 12:5 and 35:6 at $window', (tester) async {
      await pumpHeader(tester, window);
      final wide = window >= 900;
      for (final (image, height, ratio) in [(logo, wide ? 64.0 : 40.0, 12 / 5), (wordmark, wide ? 38.0 : 26.0, 35 / 6)]) {
        final size = tester.getSize(find.image(image));
        expect(size.height, height, reason: image.assetName);
        expect(size.width / size.height, closeTo(ratio, .001), reason: image.assetName);
        expect(tester.widget<Image>(find.image(image)).fit, BoxFit.contain, reason: image.assetName);
      }
    });
  }

  for (final window in [390.0, 768.0]) {
    testWidgets('011 FR-2.a a white card, the logo left and the pill right in its first row, at $window', (tester) async {
      await pumpHeader(tester, window);
      final card = tester.widget<AppCard>(find.byType(AppCard));
      expect(card.color, Colors.white);
      expect(card.radius, 20);
      final box = tester.getRect(find.byType(AppCard));
      final mark = tester.getRect(find.image(logo));
      final status = tester.getRect(find.byWidget(pill));
      expect(box.width, window < 600 ? window - 40 : window - 121);
      expect(mark.height, 40);
      expect(mark.left, box.left + 15); // 14 padding inside the 1 px border
      expect(status.right, box.right - 15);
      expect(status.top, box.top + 13); // 12 padding inside the border
      expect(mark.center.dy, status.center.dy);
      expect(status.left - mark.right, greaterThanOrEqualTo(12));
    });

    testWidgets('011 FR-2.b below a line, the wordmark left and career over campus right, at $window', (tester) async {
      await pumpHeader(tester, window);
      final box = tester.getRect(find.byType(AppCard));
      final line = tester.getRect(find.byType(Divider));
      final divider = tester.widget<Divider>(find.byType(Divider));
      expect((divider.color, divider.thickness, line.height), (O.divider, 1, 1));
      expect(line.top, tester.getRect(find.byWidget(pill)).bottom + 10);

      final mark = tester.getRect(find.image(wordmark));
      final text = find.text('$career\n$campus');
      final textBox = tester.getRect(text);
      expect(mark.height, 26);
      expect(mark.left, box.left + 15);
      expect(textBox.left, closeTo(mark.right + 10, .001));
      expect(textBox.right, closeTo(box.right - 15, .001));
      expect(min(textBox.top, mark.top), closeTo(line.bottom + 10, .001));
      expect(box.bottom, closeTo(max(textBox.bottom, mark.bottom) + 13, .001));

      final paragraph = tester.renderObject<RenderParagraph>(text);
      Rect lineOf(int start, int length) => paragraph
          .getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: start + length))
          .single
          .toRect();
      final first = lineOf(0, career.length);
      final second = lineOf(career.length + 1, campus.length);
      expect(second.top, greaterThanOrEqualTo(first.bottom - .5));
      expect(first.right, closeTo(textBox.width, .5));
      expect(second.right, closeTo(textBox.width, .5));

      final style = tester.widget<Text>(text).style!;
      expect((style.fontFamily, style.fontSize, style.fontWeight, style.color, style.height),
          ('Inter', 11.5, FontWeight.w600, O.primary, 1.25));
    });
  }

  for (final window in [900.0, 1280.0]) {
    testWidgets('011 FR-3.a 011 FR-2.a 011 FR-2.b the wide card, not the phone card, at $window', (tester) async {
      await pumpHeader(tester, window);
      final card = tester.widget<AppCard>(find.byType(AppCard));
      expect(card.color, Colors.white);
      final inCard = find.byType(AppCard);
      Finder held(Finder f) => find.descendant(of: inCard, matching: f);
      final text = find.text('$career · $campus');
      for (final f in [find.image(logo), find.byType(VerticalDivider), find.image(wordmark), text]) {
        expect(held(f), findsOneWidget);
      }
      expect(find.byType(Divider), findsNothing);

      final box = tester.getRect(inCard);
      final mark = tester.getRect(find.image(logo));
      final line = tester.getRect(find.byType(VerticalDivider));
      final name = tester.getRect(find.image(wordmark));
      final textBox = tester.getRect(text);
      final divider = tester.widget<VerticalDivider>(find.byType(VerticalDivider));
      expect((divider.color, divider.thickness, line.width), (O.border, 1, 1));
      expect(mark.size, const Size(153.6, 64));
      expect(name.height, 38);
      expect(name.width, closeTo(221.7, .05));
      expect(mark.left, closeTo(box.left + 23, .001)); // 22 padding inside the 1 px border
      expect(mark.top, closeTo(box.top + 15, .001)); // 14 padding inside the border
      expect(line.left, closeTo(mark.right + 24, .001));
      expect(line.height, 64);
      expect(name.left, closeTo(line.right + 24, .001));
      expect(textBox.left, name.left);
      expect(textBox.top, closeTo(name.bottom + 6, .001));
      expect(box.right, closeTo(max(textBox.right, name.right) + 23, .001));
      expect(lineTops(tester, text, 0, '$career · $campus'.length), hasLength(1));
      final style = tester.widget<Text>(text).style!;
      expect((style.fontFamily, style.fontSize, style.fontWeight, style.color), ('Inter', 14, FontWeight.w600, O.primary));
    });
  }

  testWidgets('011 FR-3.a 011 FR-3.b at 899 the phone card, with the pill inside it', (tester) async {
    await pumpHeader(tester, 899);
    expect(find.byType(VerticalDivider), findsNothing);
    expect(find.text('$career · $campus'), findsNothing);
    expect(tester.getSize(find.image(logo)).height, 40);
    expect(tester.getSize(find.image(wordmark)).height, 26);
    expect(find.descendant(of: find.byType(AppCard), matching: find.byWidget(pill)), findsOneWidget);
  });

  for (final window in [900.0, 1280.0, 1920.0]) {
    testWidgets('011 FR-3.b the pill outside the card, at the right end of the header row, at $window', (tester) async {
      await pumpHeader(tester, window);
      expect(find.descendant(of: find.byType(AppCard), matching: find.byWidget(pill)), findsNothing);
      final header = tester.getRect(find.byType(BrandHeader));
      final box = tester.getRect(find.byType(AppCard));
      final status = tester.getRect(find.byWidget(pill));
      expect(header.width, window == 1920 ? 1200 : window - 121);
      expect(box.left, header.left);
      expect(status.right, header.right);
      expect(status.left - box.right, greaterThanOrEqualTo(16));
      expect(status.center.dy, box.center.dy);
      expect(header.height, box.height);
    });
  }

  for (final window in [320.0, 360.0, 390.0, 599.0, 600.0, 899.0, 900.0, 1280.0, 1920.0]) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('011 FR-4.a 011 FR-4.f no overflow, a full-size wordmark and pill, at $window, text $textScale',
          (tester) async {
        await pumpHeader(tester, window, textScale: textScale); // expects no exception
        final height = window < 900 ? 26.0 : 38.0;
        final name = tester.getSize(find.image(wordmark));
        expect(name.height, height);
        expect(name.width, closeTo(height * 35 / 6, .001));
        final status = tester.renderObject<RenderBox>(find.byWidget(pill));
        expect(status.size.width, status.getMaxIntrinsicWidth(double.infinity));
        final header = tester.getRect(find.byType(BrandHeader));
        for (final f in [find.image(logo), find.image(wordmark), find.byWidget(pill), find.byType(AppCard)]) {
          final r = tester.getRect(f);
          expect(r.left, greaterThanOrEqualTo(header.left));
          expect(r.right, lessThanOrEqualTo(header.right + .001));
        }
      });
    }
  }

  testWidgets('011 FR-4.b 011 FR-1.d at 320 and text 1.3 the logo shrinks, the pill does not', (tester) async {
    await pumpHeader(tester, 320, textScale: 1.3);
    final mark = tester.getRect(find.image(logo));
    final status = tester.getRect(find.byWidget(pill));
    expect(mark.width, lessThan(96));
    expect(mark.height, 40);
    expect(tester.widget<Image>(find.image(logo)).fit, BoxFit.contain);
    expect(status.width, tester.renderObject<RenderBox>(find.byWidget(pill)).getMaxIntrinsicWidth(double.infinity));
    expect(status.left - mark.right, closeTo(12, .001));
    expect(status.right, tester.getRect(find.byType(AppCard)).right - 15);
  });

  for (final (window, textScale) in [(360.0, 1.0), (320.0, 1.3)]) {
    testWidgets('011 FR-4.c 011 FR-4.f the career wraps beside the wordmark between words, at $window, text $textScale',
        (tester) async {
      await pumpHeader(tester, window, textScale: textScale);
      const both = '$career\n$campus';
      final text = find.text(both);
      final textBox = tester.getRect(text);
      expect(textBox.left, closeTo(tester.getRect(find.image(wordmark)).right + 10, .001));
      expect(textBox.right, closeTo(tester.getRect(find.byType(AppCard)).right - 15, .001));
      expect(lineTops(tester, text, 0, both.length).length, greaterThan(2));
      for (final word in RegExp(r'\S+').allMatches(both)) {
        expect(lineTops(tester, text, word.start, word.end), hasLength(1), reason: word[0]); // spec D20
      }
      expect(tester.getSize(find.image(wordmark)).width, closeTo(26 * 35 / 6, .001));
    });
  }

  // Beyond FR-4.a's 130 %: the narrowest wide header only runs out of room at larger text.
  testWidgets('011 FR-4.c 011 FR-4.f the wide card wraps the career beside full-size marks, at 900, text 2.0',
      (tester) async {
    await pumpHeader(tester, 900, textScale: 2);
    final text = find.text('$career · $campus');
    expect(lineTops(tester, text, 0, '$career · $campus'.length).length, greaterThan(1));
    final box = tester.getRect(find.byType(AppCard));
    expect(tester.getRect(text).right, lessThanOrEqualTo(box.right - 23 + .001));
    expect(tester.getSize(find.image(logo)), const Size(153.6, 64));
    expect(tester.getSize(find.image(wordmark)).width, closeTo(38 * 35 / 6, .001));
    expect(tester.getRect(find.byWidget(pill)).left - box.right, greaterThanOrEqualTo(16 - .001));
  });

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

  testWidgets('010 FR-2.c the Original rail: the bar\'s icons over its labels, the current tab highlighted', (tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await loadOriginalFonts();
    var tapped = -1;
    await tester.pumpWidget(MaterialApp(
      theme: originalTheme(),
      home: Scaffold(body: Row(children: [OriginalRail(index: 2, onTap: (i) => tapped = i), const Expanded(child: SizedBox())])),
    ));
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.selectedIndex, 2);
    expect(rail.labelType ?? NavigationRailTheme.of(tester.element(find.byType(NavigationRail))).labelType, NavigationRailLabelType.all);
    expect(originalTheme().navigationRailTheme.indicatorColor, O.okSoft);
    expect(originalTheme().navigationRailTheme.backgroundColor, Colors.white);
    expect(tester.getSize(find.byType(OriginalRail)).width, 80);
    for (final (label, icon) in [
      ('Panel', find.byIcon(Icons.dashboard_outlined)),
      ('Historial', find.byIcon(Icons.show_chart)),
      ('Compuerta', find.byType(GateIcon)),
      ('Conexión', find.byIcon(Icons.wifi)),
    ]) {
      expect(find.text(label), findsOneWidget);
      expect(tester.getCenter(icon).dy, lessThan(tester.getCenter(find.text(label)).dy), reason: label);
    }
    final selected = tester.widget<Text>(find.text('Compuerta'));
    final other = tester.widget<Text>(find.text('Panel'));
    expect(DefaultTextStyle.of(tester.element(find.text('Compuerta'))).style.merge(selected.style).color, O.primary);
    expect(DefaultTextStyle.of(tester.element(find.text('Panel'))).style.merge(other.style).color, O.muted);
    await tester.tap(find.text('Conexión'));
    expect(tapped, 3);
  });
}

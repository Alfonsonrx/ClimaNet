import 'package:climanet/history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<double?> rising(double a, double b, int n) => [for (var i = 0; i < n; i++) a + (b - a) * i / (n - 1)];
  // Height of column c in eighths of a row, read back from the chart.
  int height(List<String> rows, int c) {
    var h = 0;
    for (final r in rows) {
      final ch = r[6 + c];
      if (ch == '█') {
        h += 8;
      } else if (ch != ' ') {
        h += '▁▂▃▄▅▆▇'.indexOf(ch) + 1;
      }
    }
    return h;
  }

  test('005 FR-2.k 7 rows of label 5 + "┤" + 36 columns, filled from the bottom', () {
    final rows = textChart(rising(21.2, 23.1, 24), 1)!;
    expect(rows, hasLength(7));
    for (final r in rows) {
      expect(r.length, 5 + 1 + 36, reason: r);
      expect(r[5], '┤');
    }
    expect(rows.last.substring(6), '█' * 36);
    for (var c = 1; c < 36; c++) {
      expect(height(rows, c), greaterThanOrEqualTo(height(rows, c - 1)));
    }
    // each column: only █ below its top glyph, only blanks above
    for (var c = 0; c < 36; c++) {
      final col = [for (final r in rows.reversed) r[6 + c]].join();
      expect(col, matches(RegExp(r'^█*[▁-▇]? *$')), reason: 'col $c');
    }
    // max 23.1 against hi 24, lo 20: 3.1 / 4 * 56 = 43.4 → 43 eighths
    expect(height(rows, 35), 43);
  });

  test('005 FR-2.k at least one eighth of a row high', () {
    final rows = textChart([0, 100], 0)!;
    expect(height(rows, 0), 1);
    expect(rows.last[6], '▁');
  });

  test('005 FR-2.k two points resample linearly to 36 columns', () {
    final rows = textChart([20.0, 20.0, 20.0], 1)!;
    expect({for (var c = 0; c < 36; c++) height(rows, c)}, hasLength(1));
  });

  test('005 FR-2.m y labels hi, mid, lo on rows top, middle, bottom', () {
    final t = textChart(rising(21.2, 23.1, 12), 1)!;
    expect([t[0].substring(0, 5), t[3].substring(0, 5), t[6].substring(0, 5)], [' 24.0', ' 22.0', ' 20.0']);
    for (final i in [1, 2, 4, 5]) {
      expect(t[i].substring(0, 5), '     ');
    }
    final h = textChart(rising(68, 74, 12), 0)!;
    expect([h[0].substring(0, 5), h[3].substring(0, 5), h[6].substring(0, 5)], ['   75', '   71', '   67']);
  });

  test('005 FR-2.c gaps are joined: columns over empty slots lie between their neighbours', () {
    final values = <double?>[20, 20, 20, null, null, null, 26, 26, 26];
    final rows = textChart(values, 1)!;
    final hs = [for (var c = 0; c < 36; c++) height(rows, c)];
    expect(hs.first, lessThan(hs.last));
    for (var c = 1; c < 36; c++) {
      expect(hs[c], greaterThanOrEqualTo(hs[c - 1]));
    }
    // trailing gaps take the nearest value (leading ones stay blank, next test)
    final edge = textChart([null, 20, 26, null], 1)!;
    expect(height(edge, 35), height(textChart([20, 20, 26, 26], 1)!, 35));
  });

  test('005 FR-2.c slots before the first reading stay blank (T09, D7)', () {
    // 12 slots, readings only in the last 2: columns at x = c·11/35 < 10 are blank
    final rows = textChart([...List<double?>.filled(10, null), 21, 23], 1)!;
    final drawn = [for (var c = 0; c < 36; c++) height(rows, c) > 0];
    expect(drawn.indexOf(true), 32);
    expect(drawn.sublist(32), everyElement(isTrue));
    for (final r in rows) {
      expect(r.substring(6, 6 + 32), ' ' * 32);
    }
    // y labels still from the readings: lo ⌊21 − 1⌋, hi ⌈23 + 0.5⌉
    expect([rows[0].substring(0, 5), rows[6].substring(0, 5)], [' 24.0', ' 20.0']);
  });

  test('005 FR-2.o no points → null; one point draws (T10)', () {
    expect(textChart([], 1), isNull);
    expect(textChart([null, null, null], 1), isNull);
    expect(textChart([21.0, 22.0], 1), isNotNull);
    // 3 slots, only the middle known: columns at x = c·2/35 < 1 (c ≤ 17) are blank (D7)
    final rows = textChart([null, 22.0, null], 1)!;
    final drawn = [for (var c = 0; c < 36; c++) height(rows, c) > 0];
    expect(drawn.indexOf(true), 18);
    expect(drawn.sublist(18), everyElement(isTrue));
  });

  test('005 FR-2.o 12 slots, only the last known → only column 35 drawn (T10)', () {
    final rows = textChart([...List<double?>.filled(11, null), 22.5], 1)!;
    expect(rows, hasLength(7));
    final drawn = [for (var c = 0; c < 36; c++) height(rows, c) > 0];
    expect(drawn.indexOf(true), 35);
    expect(drawn.where((d) => d), hasLength(1));
    // y labels from the one reading: lo ⌊22.5 − 1⌋, hi ⌈22.5 + 0.5⌉
    expect([rows[0].substring(0, 5), rows[6].substring(0, 5)], [' 23.0', ' 21.0']);
  });

  test('005 FR-2.l axis: └ and 36 ─ with ┬ under each label, labels aligned under them', () {
    final a = axisLines(['-60m', '-45', '-30', '-15', 'ahora']);
    expect(a, hasLength(2));
    expect(a[0], startsWith('     └'));
    expect(a[0].length, 42);
    expect([for (var c = 0; c < 36; c++) if (a[0][6 + c] == '┬') c], [0, 9, 18, 26, 35]);
    expect(a[1], startsWith('      -60m'));
    expect(a[1], endsWith('ahora'));
    expect(a[1].length, 42);
    expect(a[1].substring(6 + 18 - 1, 6 + 18 + 2), '-30');
  });

  test('005 FR-2.n RESUMEN table: MÍN PROM MÁX columns, TEMP (1 decimal °) and HUM (whole %) rows', () {
    final t = statsTable((min: 21.04, avg: 22.55, max: 23.1), (min: 67.6, avg: 70.2, max: 74.0));
    expect(t, [
      '┌──────┬───────┬───────┬───────┐',
      '│      │ MÍN   │ PROM  │ MÁX   │',
      '├──────┼───────┼───────┼───────┤',
      '│ TEMP │ 21.0° │ 22.6° │ 23.1° │',
      '│ HUM  │ 68%   │ 70%   │ 74%   │',
      '└──────┴───────┴───────┴───────┘',
    ]);
    expect(statsTable(null, null)[3], '│ TEMP │ --    │ --    │ --    │');
  });
}

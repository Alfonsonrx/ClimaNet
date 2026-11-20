import 'dart:collection';
import 'dart:math' as math;

import 'format.dart';

enum HistRange { h1, h24, d7 }

extension HistRangeLabel on HistRange {
  String get label => const {HistRange.h1: '1H', HistRange.h24: '24H', HistRange.d7: '7D'}[this]!;
}

class Bucket {
  double ts = 0;
  int tn = 0;
  double hs = 0;
  int hn = 0;
  int c = 0;
  int o = 0;
}

typedef Stats = ({double min, double avg, double max});

typedef HistQuery = ({
  List<double?> temp,
  List<double?> hum,
  int msgs,
  int opens,
  List<String> xLabels,
  Stats? tempStats,
  Stats? humStats,
});

int _minute(DateTime t) => t.millisecondsSinceEpoch ~/ 60000;

/// Readings and counts per UTC minute (plan §2, D2).
class History {
  final SplayTreeMap<int, Bucket> rows = SplayTreeMap();

  void add(DateTime t, {double? temp, double? hum, bool counted = false, bool opening = false}) {
    final b = rows.putIfAbsent(_minute(t), Bucket.new);
    if (temp != null) {
      b.ts += temp;
      b.tn++;
    }
    if (hum != null) {
      b.hs += hum;
      b.hn++;
    }
    if (counted) b.c++;
    if (opening) b.o++;
  }

  void prune(DateTime now) {
    final cutoff = _minute(now.subtract(const Duration(days: 7)));
    rows.removeWhere((m, _) => m < cutoff);
  }

  HistQuery query(HistRange r, DateTime now) {
    final List<DateTime> bounds; // slot i covers [bounds[i], bounds[i + 1])
    final List<String> labels;
    switch (r) {
      case HistRange.h1:
        final end = DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
        bounds = [for (var i = 0; i <= 12; i++) end.subtract(Duration(minutes: 60 - 5 * i))];
        labels = ['-60m', '-45', '-30', '-15', 'ahora'];
      case HistRange.h24:
        final h0 = DateTime(now.year, now.month, now.day, now.hour);
        bounds = [for (var i = 0; i <= 24; i++) h0.add(Duration(hours: i - 23))];
        labels = [
          for (final back in [24, 18, 12, 6]) '${now.subtract(Duration(hours: back)).hour.toString().padLeft(2, '0')}h',
          'ahora',
        ];
      case HistRange.d7:
        bounds = [for (var i = 0; i <= 7; i++) DateTime(now.year, now.month, now.day - 6 + i)];
        labels = [for (var i = 0; i < 7; i++) weekdayEs(bounds[i])];
    }
    final b = [for (final t in bounds) _minute(t)];
    final n = b.length - 1;
    final ts = List<double>.filled(n, 0), hs = List<double>.filled(n, 0);
    final tn = List<int>.filled(n, 0), hn = List<int>.filled(n, 0);
    var msgs = 0, opens = 0;
    final tMin = _Acc(), hMin = _Acc();
    var slot = 0;
    for (final MapEntry(key: m, value: row) in rows.entries) {
      if (m < b.first) continue;
      if (m >= b.last) break;
      while (m >= b[slot + 1]) {
        slot++;
      }
      ts[slot] += row.ts;
      tn[slot] += row.tn;
      hs[slot] += row.hs;
      hn[slot] += row.hn;
      msgs += row.c;
      opens += row.o;
      tMin.add(row.ts, row.tn);
      hMin.add(row.hs, row.hn);
    }
    return (
      temp: [for (var i = 0; i < n; i++) tn[i] == 0 ? null : ts[i] / tn[i]],
      hum: [for (var i = 0; i < n; i++) hn[i] == 0 ? null : hs[i] / hn[i]],
      msgs: msgs,
      opens: opens,
      xLabels: labels,
      tempStats: tMin.stats,
      humStats: hMin.stats,
    );
  }

  Map<String, Object> toJson() => {
        'v': 1,
        'rows': [
          for (final MapEntry(key: m, value: b) in rows.entries)
            {'m': m, 'ts': b.ts, 'tn': b.tn, 'hs': b.hs, 'hn': b.hn, 'c': b.c, 'o': b.o},
        ],
      };

  static History? fromJson(Object? json) {
    if (json is! Map || json['rows'] is! List) return null;
    final h = History();
    for (final r in json['rows'] as List) {
      if (r is! Map ||
          r['m'] is! int ||
          r['ts'] is! num ||
          r['tn'] is! int ||
          r['hs'] is! num ||
          r['hn'] is! int ||
          r['c'] is! int ||
          r['o'] is! int) {
        return null;
      }
      h.rows[r['m'] as int] = Bucket()
        ..ts = (r['ts'] as num).toDouble()
        ..tn = r['tn'] as int
        ..hs = (r['hs'] as num).toDouble()
        ..hn = r['hn'] as int
        ..c = r['c'] as int
        ..o = r['o'] as int;
    }
    return h;
  }
}

/// Min and max of minute averages, average of every reading.
class _Acc {
  double sum = 0, lo = double.infinity, hi = double.negativeInfinity;
  int n = 0;

  void add(double s, int count) {
    if (count == 0) return;
    sum += s;
    n += count;
    lo = math.min(lo, s / count);
    hi = math.max(hi, s / count);
  }

  Stats? get stats => n == 0 ? null : (min: lo, avg: sum / n, max: hi);
}

const _cols = 36, _rows = 7;

/// The 7 labelled rows of a 36-column block chart, or null below 2 points (plan §1, D6).
List<String>? textChart(List<double?> values, int decimals) {
  final known = [for (var i = 0; i < values.length; i++) if (values[i] != null) i];
  if (known.length < 2) return null;
  // join gaps: interpolate between neighbours; trailing gaps take the last value,
  // columns before the first reading stay blank (spec D7)
  final pts = [
    for (var i = 0; i < values.length; i++)
      values[i] ??
          () {
            final a = known.lastWhere((k) => k < i, orElse: () => known.first);
            final b = known.firstWhere((k) => k > i, orElse: () => known.last);
            return a == b ? values[a]! : values[a]! + (values[b]! - values[a]!) * (i - a) / (b - a);
          }(),
  ];
  final v = [
    for (var c = 0; c < _cols; c++)
      () {
        final x = c * (pts.length - 1) / (_cols - 1);
        final i = x.floor();
        final j = math.min(i + 1, pts.length - 1);
        return pts[i] + (pts[j] - pts[i]) * (x - i);
      }(),
  ];
  final lo = (v.reduce(math.min) - 1).floorToDouble();
  final hi = (v.reduce(math.max) + 0.5).ceilToDouble();
  final first = known.first;
  final lv = [
    for (var c = 0; c < _cols; c++)
      c * (pts.length - 1) / (_cols - 1) < first ? 0 : math.max(1, ((v[c] - lo) / (hi - lo) * _rows * 8).round()),
  ];
  String label(int r) => switch (r) {
        6 => hi.toStringAsFixed(decimals),
        3 => ((hi + lo) / 2).toStringAsFixed(decimals),
        0 => lo.toStringAsFixed(decimals),
        _ => '',
      };
  return [
    for (var r = _rows - 1; r >= 0; r--)
      '${label(r).padLeft(5)}┤${[
        for (final l in lv) r < l ~/ 8 ? '█' : (r == l ~/ 8 && l % 8 > 0 ? '▁▂▃▄▅▆▇'[l % 8 - 1] : ' ')
      ].join()}',
  ];
}

/// The x axis under a chart: ticks spread over the 36 columns, labels under them.
List<String> axisLines(List<String> labels) {
  final k = labels.length;
  final at = [for (var i = 0; i < k; i++) (i * (_cols - 1) / (k - 1)).round()];
  final ticks = List.filled(_cols, '─');
  final text = List.filled(_cols, ' ');
  for (var i = 0; i < k; i++) {
    ticks[at[i]] = '┬';
    final l = labels[i];
    final start = i == 0 ? 0 : (i == k - 1 ? _cols - l.length : at[i] - l.length ~/ 2);
    for (var j = 0; j < l.length; j++) {
      text[start + j] = l[j];
    }
  }
  return ['     └${ticks.join()}', '      ${text.join()}'];
}

/// The [RESUMEN] table: MÍN / PROM / MÁX for temperature (1 decimal, °) and humidity (whole, %).
List<String> statsTable(Stats? t, Stats? h) {
  String cell(String s) => ' ${s.padRight(6)}';
  String row(String name, Stats? s, String Function(double) f) {
    final cells = s == null ? [dash, dash, dash] : [f(s.min), f(s.avg), f(s.max)];
    return '│ ${name.padRight(4)} │${cells.map(cell).join('│')}│';
  }

  return [
    '┌──────┬───────┬───────┬───────┐',
    '│      │${[for (final c in ['MÍN', 'PROM', 'MÁX']) cell(c)].join('│')}│',
    '├──────┼───────┼───────┼───────┤',
    row('TEMP', t, (x) => '${x.toStringAsFixed(1)}°'),
    row('HUM', h, (x) => '${x.toStringAsFixed(0)}%'),
    '└──────┴───────┴───────┴───────┘',
  ];
}

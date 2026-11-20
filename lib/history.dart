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

import 'dart:math' as math;

typedef Sample = (DateTime, double);

String tempLabel(double t) => t < 18 ? 'FRESCO' : (t <= 26 ? 'AGRADABLE' : 'CALUROSO');

String humLabel(double h) => h < 40 ? '> seco' : (h <= 70 ? '> normal' : '> húmedo');

({String text, bool near}) distLabel(int d, int threshold) =>
    d < threshold ? (text: '! OBJETO CERCA', near: true) : (text: '> despejado', near: false);

List<Sample> _lastHour(List<Sample> samples, DateTime now) => [
      for (final s in samples)
        if (!now.isBefore(s.$1) && now.difference(s.$1) < const Duration(minutes: 60)) s,
    ];

({double min, double max, double delta})? hourStats(List<Sample> samples, DateTime now) {
  final h = _lastHour(samples, now);
  if (h.isEmpty) return null;
  h.sort((a, b) => a.$1.compareTo(b.$1));
  final v = h.map((s) => s.$2);
  return (min: v.reduce(math.min), max: v.reduce(math.max), delta: h.last.$2 - h.first.$2);
}

String deltaText(double d) => '${d >= 0 ? '+' : ''}${(d + 0).toStringAsFixed(1)}';

String sparkline(List<Sample> samples, DateTime now) {
  final h = _lastHour(samples, now);
  if (h.length < 2) return '';
  final sums = List<double>.filled(40, 0);
  final counts = List<int>.filled(40, 0);
  for (final s in h) {
    final k = 39 - now.difference(s.$1).inSeconds ~/ 90;
    sums[k] += s.$2;
    counts[k]++;
  }
  final v = [for (var k = 0; k < 40; k++) counts[k] == 0 ? null : sums[k] / counts[k]];
  final vals = v.whereType<double>();
  final lo = vals.reduce(math.min);
  final span = math.max(vals.reduce(math.max) - lo, 0.4);
  return v.map((x) => x == null ? ' ' : '▁▂▃▄▅▆▇█'[((x - lo) / span * 7).round()]).join();
}

String humBar(double h) {
  final n = (h / 100 * 14).round().clamp(0, 14);
  return '[${'█' * n}${'░' * (14 - n)}]';
}

String distTrack(int? d, int threshold) {
  final obj = d == null ? null : math.min(13, math.max(0, d) ~/ 5);
  final mark = math.min(13, threshold ~/ 5);
  return '))${[for (var i = 0; i < 14; i++) i == obj ? '■' : (i == mark ? '¦' : '·')].join()}';
}

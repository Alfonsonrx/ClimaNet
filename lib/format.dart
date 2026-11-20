const dash = '--';
const clockDash = '--:--:--';

const _weekdays = ['lu', 'ma', 'mi', 'ju', 'vi', 'sa', 'do'];

String _two(int v) => v.toString().padLeft(2, '0');

String thousands(int n) {
  final s = n.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write('.');
    out.write(s[i]);
  }
  return n < 0 ? '-$out' : out.toString();
}

String hhmm(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

String hhmmss(DateTime t) => '${hhmm(t)}:${_two(t.second)}';

String dec1(num? v) => v == null ? dash : v.toStringAsFixed(1);

String weekdayEs(DateTime d) => _weekdays[d.weekday - 1];

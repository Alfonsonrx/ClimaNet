import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/readings.dart';

void main() {
  final now = DateTime(2026, 11, 20, 12);
  Sample ago(Duration d, double v) => (now.subtract(d), v);

  test('003 FR-3.e fewer than 2 samples draws no line', () {
    expect(sparkline([ago(Duration.zero, 20)], now), '');
    expect(sparkline([], now), '');
    expect(sparkline([ago(Duration.zero, 20), ago(const Duration(minutes: 61), 21)], now), '');
    expect(sparkline([ago(Duration.zero, 20), ago(const Duration(minutes: 1), 21)], now).length, 40);
  });

  test('003 FR-3.f temperature label thresholds', () {
    expect(tempLabel(17.9), 'FRESCO');
    expect(tempLabel(18), 'AGRADABLE');
    expect(tempLabel(26), 'AGRADABLE');
    expect(tempLabel(26.1), 'CALUROSO');
  });

  final hour = [
    ago(const Duration(minutes: 61), 22.1),
    ago(const Duration(minutes: 30), 23.0),
    ago(Duration.zero, 24.6),
  ];

  test('003 FR-3.g min and max over the last 60 minutes', () {
    final s = hourStats(hour, now)!;
    expect(s.min, 23.0);
    expect(s.max, 24.6);
    expect(hourStats([ago(const Duration(minutes: 61), 22.1)], now), isNull);
    expect(hourStats([], now), isNull);
  });

  test('003 FR-3.h delta is newest minus oldest with sign', () {
    expect(deltaText(hourStats(hour, now)!.delta), '+1.6');
    expect(deltaText(hourStats([ago(const Duration(minutes: 5), 24.6), ago(Duration.zero, 24.3)], now)!.delta), '-0.3');
    expect(deltaText(hourStats([ago(Duration.zero, 24.6)], now)!.delta), '+0.0');
    expect(deltaText(-0.0), '+0.0');
  });

  test('003 FR-3.i sparkline of 40 block characters', () {
    final rising = [for (var i = 0; i < 40; i++) ago(Duration(seconds: 90 * i), 20 + (39 - i) * 0.1)];
    final line = sparkline(rising, now);
    expect(line.length, 40);
    expect(line[0], '▁');
    expect(line[39], '█');

    final flat = [for (var i = 0; i < 40; i++) ago(Duration(seconds: 90 * i), 21)];
    expect(sparkline(flat, now), '▁' * 40);

    final gap = [for (var i = 0; i < 40; i++) if (i != 19) ago(Duration(seconds: 90 * i), 21.0 + i * 0.01)];
    final gapLine = sparkline(gap, now);
    expect(gapLine.length, 40);
    expect(gapLine[20], ' ');
    expect(gapLine.replaceFirst(' ', '').contains(' '), isFalse);
  });

  test('003 FR-4.d humidity bar of 14 cells', () {
    expect(humBar(75.8), '[███████████░░░]');
    expect(humBar(0), '[${'░' * 14}]');
    expect(humBar(120), '[${'█' * 14}]');
    expect(humBar(-5), '[${'░' * 14}]');
  });

  test('003 FR-4.e humidity label thresholds', () {
    expect(humLabel(39.9), '> seco');
    expect(humLabel(40), '> normal');
    expect(humLabel(70), '> normal');
    expect(humLabel(70.1), '> húmedo');
  });

  test('003 FR-5.e distance track marks the object cell', () {
    final t = distTrack(32, 20);
    expect(t.length, 16);
    expect(t.startsWith('))'), isTrue);
    expect(t.substring(2).indexOf('■'), 6);
    expect(distTrack(140, 20).substring(2).indexOf('■'), 13);
    expect(distTrack(null, 20).contains('■'), isFalse);
    expect(distTrack(null, 20).length, 16);
  });

  test('003 FR-5.f opening mark unless the object is in that cell', () {
    expect(distTrack(32, 20).substring(2).indexOf('¦'), 4);
    final same = distTrack(22, 20).substring(2);
    expect(same[4], '■');
    expect(same.contains('¦'), isFalse);
  });

  test('003 FR-5.g distance label against the opening distance', () {
    expect(distLabel(19, 20), (text: '! OBJETO CERCA', near: true));
    expect(distLabel(20, 20), (text: '> despejado', near: false));
  });
}

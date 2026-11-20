import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/format.dart';

void main() {
  test('001 FR-4.a thousands separator', () {
    expect(thousands(999), '999');
    expect(thousands(1204), '1.204');
    expect(thousands(120960), '120.960');
    expect(thousands(-1204), '-1.204');
  });

  test('001 FR-4.b 24-hour zero-padded clock times', () {
    expect(hhmm(DateTime(2026, 1, 1, 9, 5)), '09:05');
    expect(hhmmss(DateTime(2026, 1, 1, 21, 33, 5)), '21:33:05');
  });

  test('001 FR-4.c one decimal with dot separator', () {
    expect(dec1(24.64), '24.6');
    expect(dec1(18), '18.0');
  });

  test('001 FR-4.g double dash for a missing value and a missing clock time', () {
    expect(dec1(null), '--');
    expect(dash, '--');
    expect(clockDash, '--:--:--');
  });

  test('001 FR-4.f two-letter Spanish weekdays', () {
    const expected = ['lu', 'ma', 'mi', 'ju', 'vi', 'sa', 'do'];
    for (var i = 0; i < 7; i++) {
      // 2026-11-16 is a Monday.
      expect(weekdayEs(DateTime(2026, 11, 16 + i)), expected[i]);
    }
  });
}

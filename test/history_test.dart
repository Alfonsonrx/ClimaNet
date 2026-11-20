import 'package:climanet/history.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter_test/flutter_test.dart';

int minuteOf(DateTime t) => t.millisecondsSinceEpoch ~/ 60000;

void main() {
  final now = DateTime(2026, 11, 18, 14, 20, 30); // a Wednesday

  test('005 FR-1.a readings add to the bucket of their arrival minute', () {
    final h = History()
      ..add(DateTime(2026, 11, 18, 14, 20, 1), temp: 24)
      ..add(DateTime(2026, 11, 18, 14, 20, 59), temp: 25, hum: 70)
      ..add(DateTime(2026, 11, 18, 14, 21), hum: 71);
    final b = h.rows[minuteOf(DateTime(2026, 11, 18, 14, 20))]!;
    expect((b.ts, b.tn, b.hs, b.hn), (49.0, 2, 70.0, 1));
    expect(h.rows, hasLength(2));
  });

  test('005 FR-1.b every counted message adds to c of its minute', () {
    final h = History();
    for (var i = 0; i < 3; i++) {
      h.add(now, counted: true);
    }
    expect(h.rows[minuteOf(now)]!.c, 3);
  });

  test('005 FR-1.c an opening adds to o of its minute', () {
    final h = History()..add(now, opening: true);
    expect(h.rows[minuteOf(now)]!.o, 1);
  });

  test('005 FR-1.d prune drops buckets older than 7 days', () {
    final h = History()
      ..add(now.subtract(const Duration(days: 8)), temp: 1)
      ..add(now.subtract(const Duration(days: 6)), temp: 2);
    h.prune(now);
    expect(h.rows.values.map((b) => b.ts), [2.0]);
  });

  test('005 FR-1.e JSON round trip keeps every row', () {
    final h = History()
      ..add(now, temp: 24.5, hum: 70, counted: true, opening: true)
      ..add(now.add(const Duration(minutes: 1)), counted: true);
    final back = History.fromJson(h.toJson())!;
    expect(back.toJson(), h.toJson());
    expect(History.fromJson({'v': 1, 'rows': 'x'}), isNull);
    expect(History.fromJson([1, 2]), isNull);
    expect(History.fromJson({'v': 1, 'rows': [{'m': 'x'}]}), isNull);
  });

  test('005 FR-2.b query lengths 12/24/7, each slot the average of its readings, ending now', () {
    final h = History();
    // one reading per minute for 7 days: temp = minutes before now's minute, hum = 50
    for (var k = 0; k < 7 * 24 * 60; k++) {
      h.add(DateTime(2026, 11, 18, 14, 20).subtract(Duration(minutes: k)), temp: k.toDouble(), hum: 50);
    }
    final q1 = h.query(HistRange.h1, now);
    expect(q1.temp, hasLength(12));
    expect(q1.temp.last, 2.0); // minutes 0..4 before now → avg 2
    expect(q1.temp.first, 57.0); // minutes 55..59 before now
    expect(q1.hum.every((v) => v == 50), isTrue);
    final q24 = h.query(HistRange.h24, now);
    expect(q24.temp, hasLength(24));
    expect(q24.temp.last, 10.0); // 14:00..14:20 → k 0..20 → avg 10
    expect(q24.temp[22], 21 + 29.5); // 13:00..13:59 → k 21..80
    final q7 = h.query(HistRange.d7, now);
    expect(q7.temp, hasLength(7));
    expect(q7.temp.last, (14 * 60 + 20) / 2); // today 00:00..14:20
  });

  test('005 FR-2.c a slot with no readings is null', () {
    final h = History()
      ..add(DateTime(2026, 11, 18, 2, 30), temp: 20)
      ..add(DateTime(2026, 11, 18, 6, 30), temp: 22);
    final q = h.query(HistRange.h24, now);
    double? at(int hour) => q.temp[23 - (14 - hour)];
    expect((at(2), at(3), at(4), at(5), at(6)), (20.0, null, null, null, 22.0));
  });

  test('005 FR-2.l x labels for 1H, 24H and 7D', () {
    final h = History();
    expect(h.query(HistRange.h1, now).xLabels, ['-60m', '-45', '-30', '-15', 'ahora']);
    expect(h.query(HistRange.h24, now).xLabels, ['14h', '20h', '02h', '08h', 'ahora']);
    expect(h.query(HistRange.d7, now).xLabels, ['ju', 'vi', 'sa', 'do', 'lu', 'ma', 'mi']);
  });

  test('005 FR-2.p message and opening counts of the selected range only', () {
    final h = History()
      ..add(now, counted: true, opening: true)
      ..add(now.subtract(const Duration(minutes: 30)), counted: true)
      ..add(now.subtract(const Duration(hours: 2)), counted: true, opening: true)
      ..add(now.subtract(const Duration(days: 3)), counted: true);
    final q1 = h.query(HistRange.h1, now);
    expect((q1.msgs, q1.opens), (2, 1));
    final q24 = h.query(HistRange.h24, now);
    expect((q24.msgs, q24.opens), (3, 2));
    final q7 = h.query(HistRange.d7, now);
    expect((q7.msgs, q7.opens), (4, 2));
  });

  test('005 FR-2.o readings only in the last 5 minutes → 1H and 7D have exactly 1 known slot (T10)', () {
    final h = History();
    for (var s = 0; s < 4 * 60; s += 5) {
      h.add(now.subtract(Duration(seconds: s)), temp: 22, hum: 65);
    }
    for (final r in [HistRange.h1, HistRange.d7]) {
      final q = h.query(r, now);
      expect(q.temp.where((v) => v != null), [22.0], reason: r.label);
      expect(q.hum.where((v) => v != null), [65.0], reason: r.label);
      expect(textChart(q.temp, 1), isNotNull, reason: r.label);
    }
  });

  test('005 FR-2.n stats: min and max of minute averages, average of all readings', () {
    final h = History()
      ..add(now, temp: 20)
      ..add(now, temp: 22)
      ..add(now.subtract(const Duration(minutes: 2)), temp: 26, hum: 60);
    final q = h.query(HistRange.h1, now);
    expect(q.tempStats, (min: 21.0, avg: 68 / 3, max: 26.0));
    expect(q.humStats, (min: 60.0, avg: 60.0, max: 60.0));
    expect(History().query(HistRange.h1, now).tempStats, isNull);
  });

  group('through the store', () {
    late DateTime t;
    late ClimaStore store;
    setUp(() {
      t = now;
      store = ClimaStore(
        publish: (_, _, _) {},
        connect: (_) {},
        disconnect: () {},
        saveSettings: (_) {},
        settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
        clock: () => t,
      )
        ..registerReadings()
        ..registerGate();
    });
    Bucket bucket() => store.history.rows[minuteOf(t)]!;

    test('005 FR-1.a accepted temperatures and humidities reach the history; rejected ones do not', () {
      store.onMessage('climanet/temperatura', '24');
      store.onMessage('climanet/temperatura', '25');
      store.onMessage('climanet/temperatura', 'hot');
      store.onMessage('climanet/humedad', '70.5');
      expect((bucket().ts, bucket().tn, bucket().hs, bucket().hn), (49.0, 2, 70.5, 1));
    });

    test('005 FR-1.b every message counts, on any topic', () {
      store.onMessage('climanet/temperatura', '24');
      store.onMessage('other/topic', 'x');
      store.onMessage('climanet/estado', 'abierta');
      expect(bucket().c, 3);
    });

    test('005 FR-1.c closed → open counts one opening; open → open does not', () {
      store.onMessage('climanet/estado', 'abierta');
      expect(bucket().o, 0);
      store.onMessage('climanet/estado', 'cerrada');
      store.onMessage('climanet/estado', 'abierta');
      store.onMessage('climanet/estado', 'abierta');
      expect(bucket().o, 1);
    });

    test('005 FR-1.e the store starts from a restored history', () {
      final h = History()..add(t, temp: 20);
      final s = ClimaStore(
        publish: (_, _, _) {},
        connect: (_) {},
        disconnect: () {},
        saveSettings: (_) {},
        settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
        history: h,
      );
      expect(s.history, same(h));
    });
  });
}

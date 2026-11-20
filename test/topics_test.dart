import 'package:climanet/topics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final d = TopicSet.defaults;

  test('006 FR-1.a defaults: prefix, eight suffixes, groups and JSON keys', () {
    expect(d.prefix, 'climanet/');
    expect(d.suffixes, {
      TopicKey.temp: 'temperatura',
      TopicKey.hum: 'humedad',
      TopicKey.dist: 'distancia',
      TopicKey.estado: 'estado',
      TopicKey.angulo: 'angulo',
      TopicKey.modo: 'compuerta/modo',
      TopicKey.set: 'compuerta/set',
      TopicKey.umbral: 'compuerta/umbral',
    });
    for (final k in TopicKey.values) {
      expect(k.defaultSuffix, d.suffixes[k]);
    }
    expect(TopicKey.values.map((k) => k.key), [
      'temp',
      'hum',
      'dist',
      'estado',
      'angulo',
      'modo',
      'set',
      'umbral',
    ]);
    expect(TopicKey.values.where((k) => k.group == TopicDir.sub), [
      TopicKey.temp,
      TopicKey.hum,
      TopicKey.dist,
      TopicKey.estado,
      TopicKey.angulo,
      TopicKey.modo,
    ]);
    expect(TopicKey.values.where((k) => k.group == TopicDir.pub), [
      TopicKey.set,
      TopicKey.umbral,
    ]);
  });

  test('006 FR-1.b full name is prefix then suffix', () {
    final s = d.withPrefix('a/').withSuffix(TopicKey.temp, 't');
    expect(s.full(TopicKey.temp), 'a/t');
    expect(d.full(TopicKey.set), 'climanet/compuerta/set');
  });

  test('006 FR-1.a toJson and fromJson round trip', () {
    final s = d.withPrefix('x/').withSuffix(TopicKey.hum, 'h');
    final json = s.toJson();
    expect(json['prefix'], 'x/');
    expect((json['suffixes']! as Map)['hum'], 'h');
    expect(TopicSet.fromJson(json), s);
    expect(TopicSet.fromJson(json).hashCode, s.hashCode);
    expect(TopicSet.fromJson(d.toJson()), d);
    expect(s == d, isFalse);
  });

  test('006 FR-1.a fromJson rejects incomplete or wrong shapes', () {
    expect(TopicSet.fromJson({'prefix': 'x'}), isNull);
    expect(TopicSet.fromJson('nope'), isNull);
    expect(TopicSet.fromJson(null), isNull);
    final partial = Map<String, Object>.from(d.toJson())
      ..['suffixes'] = {'temp': 't'};
    expect(TopicSet.fromJson(partial), isNull);
    final nonString = Map<String, Object>.from(d.toJson())..['prefix'] = 1;
    expect(TopicSet.fromJson(nonString), isNull);
  });

  test('006 FR-2.d invalid prefix: empty, space, #, +, whitespace', () {
    for (final p in ['', 'a b', 'a#', 'a+', 'a\tb']) {
      expect(problems(d.withPrefix(p)).prefix, Problem.invalid, reason: p);
    }
    expect(problems(d.withPrefix('x/')).prefix, isNull);
  });

  test('006 FR-2.e invalid suffix: empty, space, #, +', () {
    for (final s in ['', 'a b', '#', 'a/+']) {
      final p = problems(d.withSuffix(TopicKey.dist, s));
      expect(p.topics, {TopicKey.dist: Problem.invalid}, reason: s);
    }
    expect(problems(d).topics, isEmpty);
  });

  test('006 FR-2.f equal full names mark both topics duplicate', () {
    final s = d
        .withSuffix(TopicKey.temp, 'datos')
        .withSuffix(TopicKey.hum, 'datos');
    expect(problems(s).topics, {
      TopicKey.temp: Problem.duplicate,
      TopicKey.hum: Problem.duplicate,
    });
    expect(problems(s).prefix, isNull);
  });

  test('006 FR-2.e 006 FR-2.f invalid wins over duplicate', () {
    final s = d.withSuffix(TopicKey.temp, '').withSuffix(TopicKey.hum, '');
    expect(problems(s).topics, {
      TopicKey.temp: Problem.invalid,
      TopicKey.hum: Problem.invalid,
    });
  });

  test('006 FR-2.h diff lists only changed full names in key order', () {
    final e = d.withSuffix(TopicKey.hum, 'h').withSuffix(TopicKey.set, 's');
    expect(diff(d, e), [
      ('climanet/humedad', 'climanet/h'),
      ('climanet/compuerta/set', 'climanet/s'),
    ]);
    expect(diff(d, d), isEmpty);
  });

  test('006 FR-2.h prefix change shows 3 pairs then the remainder', () {
    final lines = diffLines(d, d.withPrefix('e2/'));
    expect(lines, [
      ('-', 'climanet/temperatura'),
      ('+', 'e2/temperatura'),
      ('-', 'climanet/humedad'),
      ('+', 'e2/humedad'),
      ('-', 'climanet/distancia'),
      ('+', 'e2/distancia'),
      ('…', '+5 cambios más'),
    ]);
  });

  test('006 FR-2.h one change is one pair, no change is empty', () {
    expect(diffLines(d, d.withSuffix(TopicKey.estado, 'e')), [
      ('-', 'climanet/estado'),
      ('+', 'climanet/e'),
    ]);
    expect(diffLines(d, d), isEmpty);
  });

  test('006 FR-2.h exactly 3 changes has no remainder line', () {
    final e = d
        .withSuffix(TopicKey.temp, 'a')
        .withSuffix(TopicKey.hum, 'b')
        .withSuffix(TopicKey.dist, 'c');
    expect(diffLines(d, e), hasLength(6));
  });

  test('006 FR-2.j status line', () {
    expect(
      statusLine(d, d.withPrefix('a b')),
      '! tópico inválido: sin espacios, sin # ni +',
    );
    expect(
      statusLine(
        d,
        d.withSuffix(TopicKey.temp, 'x').withSuffix(TopicKey.hum, 'x'),
      ),
      '! tópico repetido',
    );
    expect(
      statusLine(d, d.withSuffix(TopicKey.temp, 'x')),
      '~ 1 cambio sin guardar',
    );
    expect(
      statusLine(
        d,
        d.withSuffix(TopicKey.temp, 'x').withSuffix(TopicKey.hum, 'y'),
      ),
      '~ 2 cambios sin guardar',
    );
    expect(statusLine(d, d), '# sin cambios');
  });

  test('006 FR-2.j inválido wins when both kinds of invalid exist', () {
    final e = d
        .withSuffix(TopicKey.temp, 'x')
        .withSuffix(TopicKey.hum, 'x')
        .withSuffix(TopicKey.dist, '#');
    expect(statusLine(d, e), '! tópico inválido: sin espacios, sin # ni +');
  });
}

enum TopicDir { sub, pub }

enum TopicKey { temp, hum, dist, estado, angulo, modo, set, umbral }

extension TopicKeyInfo on TopicKey {
  String get key => name;

  TopicDir get group =>
      index < TopicKey.set.index ? TopicDir.sub : TopicDir.pub;

  String get defaultSuffix => switch (this) {
    TopicKey.temp => 'temperatura',
    TopicKey.hum => 'humedad',
    TopicKey.dist => 'distancia',
    TopicKey.estado => 'estado',
    TopicKey.angulo => 'angulo',
    TopicKey.modo => 'compuerta/modo',
    TopicKey.set => 'compuerta/set',
    TopicKey.umbral => 'compuerta/umbral',
  };
}

class TopicSet {
  const TopicSet(this.prefix, this.suffixes);
  final String prefix;
  final Map<TopicKey, String> suffixes;

  static final TopicSet defaults = TopicSet('climanet/', {
    for (final k in TopicKey.values) k: k.defaultSuffix,
  });

  String full(TopicKey k) => prefix + suffixes[k]!;

  Map<String, Object> toJson() => {
    'prefix': prefix,
    'suffixes': {for (final k in TopicKey.values) k.key: suffixes[k]!},
  };

  static TopicSet? fromJson(Object? json) {
    if (json is! Map || json['prefix'] is! String) return null;
    final raw = json['suffixes'];
    if (raw is! Map) return null;
    final suffixes = <TopicKey, String>{};
    for (final k in TopicKey.values) {
      final v = raw[k.key];
      if (v is! String) return null;
      suffixes[k] = v;
    }
    return TopicSet(json['prefix'] as String, suffixes);
  }

  TopicSet withPrefix(String p) => TopicSet(p, suffixes);

  TopicSet withSuffix(TopicKey k, String s) =>
      TopicSet(prefix, {...suffixes, k: s});

  @override
  bool operator ==(Object other) =>
      other is TopicSet &&
      other.prefix == prefix &&
      TopicKey.values.every((k) => other.suffixes[k] == suffixes[k]);

  @override
  int get hashCode => Object.hash(
    prefix,
    Object.hashAll(TopicKey.values.map((k) => suffixes[k])),
  );
}

enum Problem { invalid, duplicate }

final _badChars = RegExp(r'[\s#+]');

bool _invalid(String s) => s.isEmpty || _badChars.hasMatch(s);

({Problem? prefix, Map<TopicKey, Problem> topics}) problems(TopicSet s) {
  final names = [for (final k in TopicKey.values) s.full(k)];
  final topics = <TopicKey, Problem>{};
  for (final k in TopicKey.values) {
    if (_invalid(s.suffixes[k]!)) {
      topics[k] = Problem.invalid;
    } else if (names.where((n) => n == s.full(k)).length > 1) {
      topics[k] = Problem.duplicate;
    }
  }
  return (prefix: _invalid(s.prefix) ? Problem.invalid : null, topics: topics);
}

List<(String before, String after)> diff(TopicSet saved, TopicSet edited) => [
  for (final k in TopicKey.values)
    if (saved.full(k) != edited.full(k)) (saved.full(k), edited.full(k)),
];

List<(String sign, String text)> diffLines(TopicSet saved, TopicSet edited) {
  final pairs = diff(saved, edited);
  return [
    for (final (b, a) in pairs.take(3)) ...[('-', b), ('+', a)],
    if (pairs.length > 3) ('…', '+${pairs.length - 3} cambios más'),
  ];
}

String statusLine(TopicSet saved, TopicSet edited) {
  final p = problems(edited);
  final probs = p.topics.values;
  if (p.prefix == Problem.invalid || probs.contains(Problem.invalid)) {
    return '! tópico inválido: sin espacios, sin # ni +';
  }
  if (probs.contains(Problem.duplicate)) return '! tópico repetido';
  final n = diff(saved, edited).length;
  if (n == 0) return '# sin cambios';
  return '~ $n ${n == 1 ? 'cambio' : 'cambios'} sin guardar';
}

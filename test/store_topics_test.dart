import 'package:flutter_test/flutter_test.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';

void main() {
  late List<(String, String, bool)> published;
  late List<TopicSet> saved;
  late List<(List<String>, List<String>)> resubs;
  late ClimaStore store;

  setUp(() {
    published = [];
    saved = [];
    resubs = [];
    store = ClimaStore(
      publish: (t, p, r) => published.add((t, p, r)),
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
      saveTopics: saved.add,
      resubscribe: (d, a) => resubs.add((d, a)),
    )
      ..registerReadings()
      ..register(TopicDef.key(TopicKey.set, dir: TopicDir.pub));
  });

  final renamed = TopicSet.defaults.withSuffix(TopicKey.temp, 't2');

  test('006 FR-1.c messages are matched by the saved full name', () {
    store.applyTopics(renamed);
    store.onMessage('climanet/t2', '24.6');
    expect(store.temp, 24.6);
    store.onMessage('climanet/temperatura', '30');
    expect(store.temp, 24.6);
  });

  test('006 FR-1.c publishKey publishes on the saved full name', () {
    store.onConnected();
    store.publishKey(TopicKey.set, 'abrir');
    expect(published, [('climanet/compuerta/set', 'abrir', false)]);
    store.applyTopics(TopicSet.defaults.withSuffix(TopicKey.set, 'cmd'));
    store.publishKey(TopicKey.set, 'cerrar');
    expect(published.last, ('climanet/cmd', 'cerrar', false));
  });

  test('006 FR-1.c subscribedNames lists the saved SUB names in order', () {
    expect(store.subscribedNames, [
      'climanet/temperatura',
      'climanet/humedad',
      'climanet/distancia',
    ]);
    store.applyTopics(renamed.withPrefix('x/'));
    expect(store.subscribedNames, ['x/t2', 'x/humedad', 'x/distancia']);
  });

  test('006 FR-2.l applyTopics saves the set and keeps it', () {
    store.applyTopics(renamed);
    expect(saved, [renamed]);
    expect(store.topicSet, renamed);
  });

  test('006 FR-3.a connected: drops the old name, adds the new one', () {
    store.onConnected();
    store.applyTopics(renamed);
    expect(resubs, hasLength(1));
    expect(resubs.single.$1, ['climanet/temperatura']);
    expect(resubs.single.$2, ['climanet/t2']);
  });

  test('006 FR-3.a an unchanged set does not resubscribe', () {
    store.onConnected();
    store.applyTopics(TopicSet.defaults);
    store.applyTopics(TopicSet.defaults.withSuffix(TopicKey.set, 'cmd'));
    expect(resubs, isEmpty);
  });

  test('006 FR-3.b onUnsubscribed logs "\$ mqtt unsub <topic>"', () {
    var n = 0;
    store.addListener(() => n++);
    store.onUnsubscribed('x');
    expect(store.log.last.kind, LogKind.cmd);
    expect(store.log.last.text, 'mqtt unsub x');
    expect(n, 1);
  });

  test('006 FR-3.c disconnected: no resubscribe, new names at next connection', () {
    store.applyTopics(renamed);
    expect(resubs, isEmpty);
    expect(store.subscribedNames, contains('climanet/t2'));
    expect(store.subscribedNames, isNot(contains('climanet/temperatura')));
  });

  test('006 FR-3.d readings and history survive a save', () {
    store.onMessage('climanet/temperatura', '24.6');
    store.onMessage('climanet/humedad', '70');
    store.applyTopics(renamed);
    expect(store.temp, 24.6);
    expect(store.hum, 70);
    expect(store.lastHour, hasLength(1));
  });
}

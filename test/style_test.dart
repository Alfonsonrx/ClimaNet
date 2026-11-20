import 'dart:io';

import 'package:climanet/persist.dart';
import 'package:climanet/store.dart';
import 'package:flutter_test/flutter_test.dart';

ClimaStore _store(List<Settings> saves, List<Settings> connects) => ClimaStore(
      publish: (_, _, _) {},
      connect: connects.add,
      disconnect: () {},
      saveSettings: saves.add,
      settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
    );

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync());
  tearDown(() => dir.deleteSync(recursive: true));

  test('007 FR-1.b fresh settings → tech', () {
    expect(loadSettings(dir).style, AppStyle.tech);
    expect(const Settings(broker: 'b', port: 1, clientId: 'c').style, AppStyle.tech);
  });

  test('007 FR-1.e saved original is restored; a file without style → tech', () {
    saveSettings(dir, const Settings(broker: 'b', port: 1, clientId: 'c', style: AppStyle.original));
    expect(loadSettings(dir).style, AppStyle.original);
    File('${dir.path}/settings.json').writeAsStringSync('{"broker":"b","port":1,"clientId":"c"}');
    final s = loadSettings(dir);
    expect(s.style, AppStyle.tech);
    expect(s.broker, 'b');
    File('${dir.path}/settings.json').writeAsStringSync('{"broker":"b","port":1,"clientId":"c","style":"neon"}');
    expect(loadSettings(dir).style, AppStyle.tech);
  });

  test('007 FR-1.e setStyle saves the style and notifies', () {
    final saves = <Settings>[];
    final store = _store(saves, []);
    var n = 0;
    store.addListener(() => n++);
    store.setStyle(AppStyle.original);
    expect(store.settings.style, AppStyle.original);
    expect(saves.single.style, AppStyle.original);
    expect(saves.single.broker, 'b.example.com');
    expect(n, 1);
  });

  test('007 FR-1.e connectWith keeps the style', () {
    final saves = <Settings>[];
    final connects = <Settings>[];
    final store = _store(saves, connects)..setStyle(AppStyle.original);
    store.connectWith('x.example.com', '1884', 'id');
    expect(saves.last.style, AppStyle.original);
    expect(connects.single.style, AppStyle.original);
  });
}

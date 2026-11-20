import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'topics.dart';

TopicSet loadTopics(Directory dir) {
  try {
    final s = TopicSet.fromJson(jsonDecode(File('${dir.path}/topics.json').readAsStringSync()));
    if (s != null) {
      final p = problems(s);
      if (p.prefix == null && p.topics.isEmpty) return s;
    }
  } catch (_) {}
  return TopicSet.defaults;
}

void saveTopics(Directory dir, TopicSet s) {
  File('${dir.path}/topics.json').writeAsStringSync(jsonEncode(s.toJson()));
}

class Settings {
  const Settings({required this.broker, required this.port, required this.clientId});
  final String broker;
  final int port;
  final String clientId;
}

Settings loadSettings(Directory dir) {
  try {
    final m = jsonDecode(File('${dir.path}/settings.json').readAsStringSync());
    if (m is Map && m['broker'] is String && m['port'] is int && m['clientId'] is String) {
      return Settings(broker: m['broker'], port: m['port'], clientId: m['clientId']);
    }
  } catch (_) {}
  final r = Random();
  final hex = List.generate(4, (_) => r.nextInt(16).toRadixString(16)).join();
  return Settings(broker: 'broker.hivemq.com', port: 1883, clientId: 'climanet-app-$hex');
}

void saveSettings(Directory dir, Settings s) {
  File('${dir.path}/settings.json').writeAsStringSync(
    jsonEncode({'broker': s.broker, 'port': s.port, 'clientId': s.clientId}),
  );
}

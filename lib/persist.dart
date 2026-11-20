import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'history.dart';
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

enum AppStyle { tech, original }

class Settings {
  const Settings({required this.broker, required this.port, required this.clientId, this.style = AppStyle.tech});
  final String broker;
  final int port;
  final String clientId;
  final AppStyle style; // 007 FR-1.b: tech until picked
}

Settings loadSettings(Directory dir) {
  try {
    final m = jsonDecode(File('${dir.path}/settings.json').readAsStringSync());
    if (m is Map && m['broker'] is String && m['port'] is int && m['clientId'] is String) {
      final style = AppStyle.values.where((v) => v.name == m['style']).firstOrNull ?? AppStyle.tech;
      return Settings(broker: m['broker'], port: m['port'], clientId: m['clientId'], style: style);
    }
  } catch (_) {}
  final r = Random();
  final hex = List.generate(4, (_) => r.nextInt(16).toRadixString(16)).join();
  return Settings(broker: 'broker.hivemq.com', port: 1883, clientId: 'climanet-app-$hex');
}

void saveSettings(Directory dir, Settings s) {
  File('${dir.path}/settings.json').writeAsStringSync(
    jsonEncode({'broker': s.broker, 'port': s.port, 'clientId': s.clientId, 'style': s.style.name}),
  );
}

History loadHistory(Directory dir) {
  try {
    return History.fromJson(jsonDecode(File('${dir.path}/history.json').readAsStringSync())) ?? History();
  } catch (_) {
    return History();
  }
}

/// Prunes, then writes via a temp file and rename so a kill mid-write keeps the old file (plan D4).
void saveHistory(Directory dir, History h, [DateTime? now]) {
  h.prune(now ?? DateTime.now());
  final tmp = File('${dir.path}/history.json.tmp')..writeAsStringSync(jsonEncode(h.toJson()), flush: true);
  tmp.renameSync('${dir.path}/history.json');
}

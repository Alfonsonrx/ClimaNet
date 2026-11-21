import 'dart:convert';
import 'dart:math';

import 'blobs.dart';
import 'history.dart';
import 'topics.dart';

TopicSet loadTopics(Blobs b) {
  try {
    final s = TopicSet.fromJson(jsonDecode(b.read('topics.json')!));
    if (s != null) {
      final p = problems(s);
      if (p.prefix == null && p.topics.isEmpty) return s;
    }
  } catch (_) {}
  return TopicSet.defaults;
}

bool saveTopics(Blobs b, TopicSet s) => b.write('topics.json', jsonEncode(s.toJson()));

enum AppStyle { tech, original }

class Settings {
  const Settings({
    required this.broker,
    required this.port,
    required this.clientId,
    this.style = AppStyle.tech,
  });
  final String broker;
  final int port;
  final String clientId;
  final AppStyle style; // 007 FR-1.b: tech until picked

  Settings copyWith({String? broker, int? port, String? clientId, AppStyle? style}) => Settings(
        broker: broker ?? this.broker,
        port: port ?? this.port,
        clientId: clientId ?? this.clientId,
        style: style ?? this.style,
      );
}

String _id(String kind) {
  final r = Random();
  return 'climanet-$kind-${List.generate(4, (_) => r.nextInt(16).toRadixString(16)).join()}';
}

/// [web]: a new client ID at every load, never the saved one (008 FR-3.f); the browser defaults (FR-3.a).
/// The transport is fixed per platform (008 D12), so a pre-D12 file's `transport`/`path` keys are ignored.
Settings loadSettings(Blobs b, {required bool web}) {
  try {
    final m = jsonDecode(b.read('settings.json')!);
    if (m is Map && m['broker'] is String && m['port'] is int && (web || m['clientId'] is String)) {
      return Settings(
        broker: m['broker'],
        port: m['port'],
        clientId: web ? _id('web') : m['clientId'],
        style: AppStyle.values.where((v) => v.name == m['style']).firstOrNull ?? AppStyle.tech,
      );
    }
  } catch (_) {}
  return web
      ? Settings(broker: 'broker.emqx.io', port: 8084, clientId: _id('web'))
      : Settings(broker: 'broker.hivemq.com', port: 1883, clientId: _id('app'));
}

/// [web]: the client ID is left out (008 FR-3.g).
bool saveSettings(Blobs b, Settings s, {required bool web}) => b.write(
      'settings.json',
      jsonEncode({
        'broker': s.broker,
        'port': s.port,
        if (!web) 'clientId': s.clientId,
        'style': s.style.name,
      }),
    );

History loadHistory(Blobs b) {
  try {
    return History.fromJson(jsonDecode(b.read('history.json')!)) ?? History();
  } catch (_) {
    return History();
  }
}

/// Prunes, then writes (temp file and rename on disk, 005 plan D4).
bool saveHistory(Blobs b, History h, [DateTime? now]) {
  h.prune(now ?? DateTime.now());
  return b.write('history.json', jsonEncode(h.toJson()));
}

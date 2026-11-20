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

/// 008 FR-2: plain MQTT, MQTT over WebSocket, over encrypted WebSocket.
enum Transport { tcp, ws, wss }

/// 008 spec D4: the two brokers this project has used; a private broker's ports are its installer's.
const knownPorts = {
  'broker.hivemq.com': {Transport.tcp: 1883, Transport.ws: 8000, Transport.wss: 8884},
  'broker.emqx.io': {Transport.tcp: 1883, Transport.ws: 8083, Transport.wss: 8084},
};

int? portFor(String broker, Transport t) => knownPorts[broker.trim()]?[t];

class Settings {
  const Settings({
    required this.broker,
    required this.port,
    required this.clientId,
    this.style = AppStyle.tech,
    this.transport = Transport.tcp,
    this.path = '/mqtt',
  });
  final String broker;
  final int port;
  final String clientId;
  final AppStyle style; // 007 FR-1.b: tech until picked
  final Transport transport;
  final String path; // the WebSocket path ("ruta"), unused over TCP

  Settings copyWith({String? broker, int? port, String? clientId, AppStyle? style, Transport? transport, String? path}) =>
      Settings(
        broker: broker ?? this.broker,
        port: port ?? this.port,
        clientId: clientId ?? this.clientId,
        style: style ?? this.style,
        transport: transport ?? this.transport,
        path: path ?? this.path,
      );

  /// What the log and the failure text name (008 FR-2.h–i): `broker:port` over TCP, a URL otherwise.
  String get target => transport == Transport.tcp ? '$broker:$port' : '${transport.name}://$broker:$port$path';

  /// The WebSocket server for the client; the client puts the port in itself (plan §1).
  String get wsUrl => '${transport.name}://$broker$path';
}

String _id(String kind) {
  final r = Random();
  return 'climanet-$kind-${List.generate(4, (_) => r.nextInt(16).toRadixString(16)).join()}';
}

/// [web]: a new client ID at every load, never the saved one (008 FR-3.f); the browser defaults (FR-3.a).
Settings loadSettings(Blobs b, {required bool web}) {
  try {
    final m = jsonDecode(b.read('settings.json')!);
    final transport = Transport.values.where((v) => v.name == m['transport']).firstOrNull ?? Transport.tcp;
    // A browser can't use TCP (008 FR-2.b): such a blob is not a browser's, so the defaults below.
    if (m is Map && m['broker'] is String && m['port'] is int && (web ? transport != Transport.tcp : m['clientId'] is String)) {
      return Settings(
        broker: m['broker'],
        port: m['port'],
        clientId: web ? _id('web') : m['clientId'],
        style: AppStyle.values.where((v) => v.name == m['style']).firstOrNull ?? AppStyle.tech,
        transport: transport,
        path: m['path'] is String ? m['path'] : '/mqtt',
      );
    }
  } catch (_) {}
  return web
      ? Settings(broker: 'broker.emqx.io', port: 8084, clientId: _id('web'), transport: Transport.wss)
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
        'transport': s.transport.name,
        'path': s.path,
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

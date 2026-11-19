import 'package:flutter/foundation.dart';

import 'format.dart';
import 'persist.dart';

enum ConnState { disconnected, connecting, connected }

enum TopicDir { sub, pub }

class TopicDef {
  const TopicDef(this.name, this.dir, {this.retain = false, this.handler});
  final String name;
  final TopicDir dir;
  final bool retain;
  final void Function(String payload, DateTime now)? handler;
}

class ClimaStore extends ChangeNotifier {
  ClimaStore({
    required this.publish,
    required this.connect,
    required this.disconnect,
    required this.saveSettings,
    required this.settings,
    this.clock = DateTime.now,
  });

  final void Function(String topic, String payload, bool retain) publish;
  final void Function(Settings) connect;
  final void Function() disconnect;
  final void Function(Settings) saveSettings;
  final DateTime Function() clock;

  Settings settings;
  ConnState conn = ConnState.disconnected;
  String? connError;
  int? latencyMs;
  int msgCount = 0;
  DateTime? connectedAt;
  final List<TopicDef> topics = [];
  final Map<String, String> lastPayload = {};

  TopicDef? _def(String topic) {
    for (final t in topics) {
      if (t.name == topic) return t;
    }
    return null;
  }

  void register(TopicDef t) => topics.add(t);

  ({String? brokerError, String? portError}) connectWith(
    String broker,
    String portText,
    String clientId,
  ) {
    broker = broker.trim();
    final port = int.tryParse(portText.trim());
    final brokerError = broker.isEmpty ? 'Ingresa un broker' : null;
    final portError =
        port == null || port < 1 || port > 65535 ? 'Puerto inválido' : null;
    if (brokerError == null && portError == null) {
      settings = Settings(broker: broker, port: port!, clientId: clientId.trim());
      saveSettings(settings);
      connect(settings);
    }
    return (brokerError: brokerError, portError: portError);
  }

  void disconnectNow() {
    disconnect();
    conn = ConnState.disconnected;
    latencyMs = null;
    notifyListeners();
  }

  void publishFor(String topic, String payload) {
    final def = _def(topic);
    if (conn != ConnState.connected || def == null) return;
    publish(topic, payload, def.retain);
    lastPayload[topic] = payload;
    notifyListeners();
  }

  void onMessage(String topic, String payload) {
    msgCount++;
    lastPayload[topic] = payload;
    _def(topic)?.handler?.call(payload, clock());
    notifyListeners();
  }

  void onConnecting() {
    conn = ConnState.connecting;
    connError = null;
    notifyListeners();
  }

  void onConnected() {
    conn = ConnState.connected;
    msgCount = 0;
    connectedAt = clock();
    latencyMs = null;
    connError = null;
    notifyListeners();
  }

  void onDisconnected([String? error]) {
    conn = ConnState.disconnected;
    latencyMs = null;
    if (error != null) {
      connError = 'No se pudo conectar a ${settings.broker}:${settings.port}';
    }
    notifyListeners();
  }

  void onLatency(int ms) {
    latencyMs = ms;
    notifyListeners();
  }

  String topicValue(String topic) =>
      conn == ConnState.connected ? (lastPayload[topic] ?? dash) : dash;
}

import 'package:flutter/foundation.dart';

import 'persist.dart';

enum ConnState { disconnected, connecting, connected }

enum TopicDir { sub, pub }

enum LogKind { cmd, ok, rx, tx, err }

class LogLine {
  const LogLine(this.kind, this.text, this.time, [this.value = '']);
  final LogKind kind;
  final String text;
  final DateTime time;
  final String value;
}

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
  final List<LogLine> log = [];
  double? temp;
  double? hum;
  int? dist;
  DateTime? lastMessageAt;
  final List<(DateTime, double)> lastHour = [];
  int threshold = 20;

  static double? _num(String payload) {
    final v = double.tryParse(payload.trim());
    return v == null || v.isNaN || v.isInfinite ? null : v;
  }

  void registerReadings() {
    register(TopicDef('climanet/temperatura', TopicDir.sub, handler: (p, now) {
      final v = _num(p);
      if (v == null) return;
      temp = v;
      lastHour.add((now, v));
      final cutoff = now.subtract(const Duration(minutes: 60));
      lastHour.removeWhere((e) => e.$1.isBefore(cutoff));
    }));
    register(TopicDef('climanet/humedad', TopicDir.sub, handler: (p, _) {
      hum = _num(p) ?? hum;
    }));
    register(TopicDef('climanet/distancia', TopicDir.sub, handler: (p, _) {
      final v = _num(p);
      if (v != null) dist = v.round();
    }));
  }

  void _log(LogKind kind, String text, [String value = '']) {
    log.add(LogLine(kind, text, clock(), value));
    if (log.length > 50) log.removeAt(0);
  }

  void onSubscribed(String topic) {
    _log(LogKind.cmd, 'mqtt sub $topic');
    notifyListeners();
  }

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
    _log(LogKind.cmd, 'mqtt disconnect');
    if (conn == ConnState.connected) _log(LogKind.err, 'conexión cerrada');
    conn = ConnState.disconnected;
    latencyMs = null;
    notifyListeners();
  }

  void publishFor(String topic, String payload) {
    final def = _def(topic);
    if (conn != ConnState.connected || def == null) return;
    publish(topic, payload, def.retain);
    _log(LogKind.tx, topic, payload);
    lastPayload[topic] = payload;
    notifyListeners();
  }

  void onMessage(String topic, String payload) {
    final now = clock();
    msgCount++;
    lastMessageAt = now;
    _log(LogKind.rx, topic, payload);
    lastPayload[topic] = payload;
    _def(topic)?.handler?.call(payload, now);
    notifyListeners();
  }

  void onConnecting() {
    conn = ConnState.connecting;
    connError = null;
    _log(LogKind.cmd, 'mqtt connect ${settings.broker}:${settings.port}');
    notifyListeners();
  }

  void onConnected() {
    conn = ConnState.connected;
    _log(LogKind.ok, 'CONNACK id=${settings.clientId}');
    msgCount = 0;
    connectedAt = clock();
    latencyMs = null;
    connError = null;
    notifyListeners();
  }

  void onDisconnected([String? error]) {
    if (error != null) {
      _log(LogKind.err, 'no se pudo conectar');
    } else if (conn == ConnState.connected) {
      _log(LogKind.err, 'conexión cerrada');
    }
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
}

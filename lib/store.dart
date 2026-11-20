import 'dart:async';

import 'package:flutter/foundation.dart';

import 'format.dart';
import 'history.dart';
import 'persist.dart';
import 'topics.dart';

export 'topics.dart' show TopicDir, TopicKey, TopicSet;

/// How long a gate command waits for its state before "! sin respuesta" (spec D13).
const gateReplyWait = Duration(seconds: 5);

enum ConnState { disconnected, connecting, connected }

enum LogKind { cmd, ok, rx, tx, err }

enum GateMode { auto, manual }

class LogLine {
  const LogLine(this.kind, this.text, this.time, [this.value = '']);
  final LogKind kind;
  final String text;
  final DateTime time;
  final String value;
}

class GateEvent {
  const GateEvent(this.open, this.time, this.src, this.detail);
  final bool open;
  final String time;
  final String src;
  final String detail;
  String get action => open ? 'ABRE' : 'CIERRA';
}

class TopicDef {
  const TopicDef(this.name, this.dir, {this.retain = false, this.handler})
      : key = null;
  TopicDef.key(TopicKey this.key,
      {this.retain = false, this.handler, TopicDir? dir})
      : name = '${TopicSet.defaults.prefix}${key.defaultSuffix}',
        dir = dir ?? key.group;
  final TopicKey? key;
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
    TopicSet? topics,
    this.saveTopics = _noSave,
    this.resubscribe = _noResub,
    History? history,
    this.web = false,
    this.https = false,
  })  : topicSet = topics ?? TopicSet.defaults,
        history = history ?? History() {
    onGateOpened.add((t) => this.history.add(t, opening: true));
  }

  static void _noSave(TopicSet _) {}
  static void _noResub(List<String> _, List<String> _) {}

  final void Function(String topic, String payload, bool retain) publish;
  final void Function(Settings) connect;
  final void Function() disconnect;
  final void Function(Settings) saveSettings;
  final DateTime Function() clock;
  final void Function(TopicSet) saveTopics;
  final void Function(List<String> drop, List<String> add) resubscribe;

  /// Running in a browser (008 FR-2.b), and that page loaded over https (FR-2.g).
  final bool web;
  final bool https;
  bool _saveFailed = false;

  TopicSet topicSet;
  final History history;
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
  bool? gateOpen;

  /// The last command got no matching state within [gateReplyWait] (FR-3.c).
  bool noResponse = false;
  bool? _awaiting; // the state the last command asked for, until it arrives
  Timer? _replyTimer;
  int? angle;
  GateMode mode = GateMode.auto;
  final List<GateEvent> events = [];
  final List<void Function(DateTime)> onGateOpened = [];

  static double? _num(String payload) {
    final v = double.tryParse(payload.trim());
    return v == null || v.isNaN || v.isInfinite ? null : v;
  }

  void registerReadings() {
    register(TopicDef.key(TopicKey.temp, handler: (p, now) {
      final v = _num(p);
      if (v == null) return;
      temp = v;
      history.add(now, temp: v);
      lastHour.add((now, v));
      final cutoff = now.subtract(const Duration(minutes: 60));
      lastHour.removeWhere((e) => e.$1.isBefore(cutoff));
    }));
    register(TopicDef.key(TopicKey.hum, handler: (p, now) {
      final v = _num(p);
      if (v == null) return;
      hum = v;
      history.add(now, hum: v);
    }));
    register(TopicDef.key(TopicKey.dist, handler: (p, _) {
      final v = _num(p);
      if (v != null) dist = v.round();
    }));
  }

  void registerGate() {
    register(TopicDef.key(TopicKey.estado, handler: (p, now) {
      final open = switch (p.trim().toLowerCase()) {
        'abierta' || 'abierto' => true, // the firmware says Abierto/Cerrado (FR-1.j)
        'cerrada' || 'cerrado' => false,
        _ => null,
      };
      if (open == null) return;
      if (gateOpen != null && gateOpen != open) {
        final auto = mode == GateMode.auto;
        events.insert(0, GateEvent(open, hhmmss(now), mode.name,
            auto ? 'dist=${dist ?? dash}cm' : 'pub compuerta/set'));
        if (events.length > 20) events.removeLast();
        if (open) {
          for (final h in onGateOpened) {
            h(now);
          }
        }
      }
      gateOpen = open;
      if (open == _awaiting) {
        _awaiting = null;
        _replyTimer?.cancel();
        noResponse = false; // FR-3.d
      }
    }));
    register(TopicDef.key(TopicKey.angulo, handler: (p, _) {
      angle = _num(p)?.round() ?? angle;
    }));
    register(TopicDef.key(TopicKey.modo, retain: true, handler: (p, _) {
      for (final m in GateMode.values) {
        if (p.trim().toLowerCase() == m.name) mode = m;
      }
    }));
    register(TopicDef.key(TopicKey.set));
    register(TopicDef.key(TopicKey.umbral, retain: true, dir: TopicDir.sub, handler: (p, _) {
      final n = int.tryParse(p.trim());
      if (n != null && n >= 5 && n <= 60) threshold = n;
    }));
  }

  void selectMode(GateMode m) {
    if (conn != ConnState.connected) return;
    mode = m;
    publishKey(TopicKey.modo, m.name);
  }

  void toggleGate() {
    final open = gateOpen != true;
    publishKey(TopicKey.set, open ? 'abrir' : 'cerrar');
    _awaiting = open;
    noResponse = false;
    _replyTimer?.cancel();
    _replyTimer = Timer(gateReplyWait, () {
      noResponse = true;
      notifyListeners();
    });
    notifyListeners();
  }

  void setThreshold(int n) {
    n = n.clamp(5, 60);
    if (n == threshold) return;
    threshold = n;
    publishKey(TopicKey.umbral, '$n');
    notifyListeners();
  }

  void nudgeThreshold(int d) => setThreshold(threshold + d);

  @override
  void dispose() {
    _replyTimer?.cancel();
    super.dispose();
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
      if (nameOf(t) == topic) return t;
    }
    return null;
  }

  void register(TopicDef t) => topics.add(t);

  String nameOf(TopicDef d) => d.key == null ? d.name : topicSet.full(d.key!);

  void publishKey(TopicKey k, String payload) =>
      publishFor(topicSet.full(k), payload);

  List<String> get subscribedNames => [
    for (final t in topics)
      if (t.dir == TopicDir.sub) nameOf(t),
  ];

  void applyTopics(TopicSet s) {
    final before = subscribedNames;
    topicSet = s;
    saveTopics(s);
    final after = subscribedNames;
    if (conn == ConnState.connected) {
      final drop = [...before.where((n) => !after.contains(n))];
      final add = [...after.where((n) => !before.contains(n))];
      if (drop.isNotEmpty || add.isNotEmpty) resubscribe(drop, add);
    }
    notifyListeners();
  }

  void onUnsubscribed(String topic) {
    _log(LogKind.cmd, 'mqtt unsub $topic');
    notifyListeners();
  }

  /// [transport] and [path] default to the saved ones (002 callers predate them).
  ({String? brokerError, String? portError, String? pathError, String? transportError}) connectWith(
    String broker,
    String portText,
    String clientId, {
    Transport? transport,
    String? path,
  }) {
    broker = broker.trim();
    transport ??= settings.transport;
    path ??= settings.path;
    final port = int.tryParse(portText.trim());
    final brokerError = broker.isEmpty ? 'Ingresa un broker' : null;
    final portError =
        port == null || port < 1 || port > 65535 ? 'Puerto inválido' : null;
    final pathError = transport != Transport.tcp && (!path.startsWith('/') || path.contains(' '))
        ? 'Ruta inválida' // 008 FR-2.f
        : null;
    final transportError = https && transport == Transport.ws ? 'Página https: usa WSS' : null; // FR-2.g
    if (brokerError == null && portError == null && pathError == null && transportError == null) {
      settings = settings.copyWith(
          broker: broker, port: port, clientId: clientId.trim(), transport: transport, path: path);
      saveSettings(settings);
      connect(settings);
    }
    return (brokerError: brokerError, portError: portError, pathError: pathError, transportError: transportError);
  }

  void setStyle(AppStyle s) {
    settings = settings.copyWith(style: s); // keeps transport and ruta (008 FR-3.h)
    saveSettings(settings);
    notifyListeners();
  }

  /// The browser refused to store (008 FR-4.c): one line per page load; the app keeps working in memory.
  void onSaveFailed() {
    if (_saveFailed) return;
    _saveFailed = true;
    _log(LogKind.err, 'no se pudo guardar');
    notifyListeners();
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
    history.add(now, counted: true);
    _log(LogKind.rx, topic, payload);
    lastPayload[topic] = payload;
    _def(topic)?.handler?.call(payload, now);
    notifyListeners();
  }

  void onConnecting() {
    conn = ConnState.connecting;
    connError = null;
    _log(LogKind.cmd, 'mqtt connect ${settings.target}');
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
      connError = 'No se pudo conectar a ${settings.target}';
    }
    notifyListeners();
  }

  /// 002 FR-3.b–d (original Conexión, 007 FR-2.b): last payload while connected; null shows as a dash.
  String? topicValue(String topic) => conn == ConnState.connected ? lastPayload[topic] : null;

  void onLatency(int ms) {
    latencyMs = ms;
    notifyListeners();
  }
}

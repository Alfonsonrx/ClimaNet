import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import 'persist.dart';
import 'store.dart';

/// The only real implementation of the store's connect/disconnect/publish closures.
class MqttLink {
  late ClimaStore store;
  MqttServerClient? _client;
  final _ping = Stopwatch();

  Future<void> connect(Settings s) async {
    _client?.disconnect();
    final c = _client = MqttServerClient.withPort(s.broker, s.clientId, s.port)
      ..keepAlivePeriod = 20
      ..autoReconnect = true // the client resubscribes by itself after a reconnect (FR-4.a)
      ..onConnected = store.onConnected
      ..onAutoReconnect = store.onDisconnected // "Desconectado" while it retries (plan D6)
      ..pingCallback = (() => _ping
        ..reset()
        ..start())
      ..pongCallback = (() => store.onLatency(_ping.elapsedMilliseconds));
    store.onConnecting();
    try {
      await c.connect();
      if (c.connectionStatus?.state != MqttConnectionState.connected) throw StateError('refused');
    } catch (e) {
      if (_client == c) store.onDisconnected('$e');
      return;
    }
    for (final n in store.subscribedNames) {
      c.subscribe(n, MqttQos.atMostOnce);
      store.onSubscribed(n);
    }
    c.updates!.listen((batch) {
      for (final m in batch) {
        final msg = m.payload as MqttPublishMessage;
        store.onMessage(m.topic, utf8.decode(msg.payload.message, allowMalformed: true));
      }
    });
  }

  void resubscribe(List<String> drop, List<String> add) {
    final c = _client;
    if (c == null || c.connectionStatus?.state != MqttConnectionState.connected) return;
    for (final n in drop) {
      c.unsubscribe(n);
      store.onUnsubscribed(n);
    }
    for (final n in add) {
      c.subscribe(n, MqttQos.atMostOnce);
      store.onSubscribed(n);
    }
  }

  void disconnect() {
    _client?.disconnect();
    _client = null;
  }

  void publish(String topic, String payload, bool retain) {
    final b = MqttClientPayloadBuilder()..addUTF8String(payload);
    _client?.publishMessage(topic, MqttQos.atLeastOnce, b.payload!, retain: retain);
  }
}

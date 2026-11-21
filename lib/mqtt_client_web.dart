import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart';

import 'persist.dart';

/// A browser reaches a broker only over WebSocket: WSS on `/mqtt` (008 D12); the client adds the port.
MqttClient makeClient(Settings s) => MqttBrowserClient.withPort('wss://${s.broker}/mqtt', s.clientId, s.port)
  ..websocketProtocols = MqttClientConstants.protocolsSingleDefault; // plan D11

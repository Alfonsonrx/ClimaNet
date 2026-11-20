import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart';

import 'persist.dart';

/// A browser reaches a broker only over WebSocket (008 FR-2.b).
MqttClient makeClient(Settings s) => MqttBrowserClient.withPort(s.wsUrl, s.clientId, s.port)
  ..websocketProtocols = MqttClientConstants.protocolsSingleDefault; // plan D11

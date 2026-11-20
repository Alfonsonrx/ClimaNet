import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import 'persist.dart';

/// Android and Windows: TCP, or WebSocket through the same class (008 plan D2). The platform's
/// certificate check stays on (no `onBadCertificate`).
MqttClient makeClient(Settings s) => s.transport == Transport.tcp
    ? MqttServerClient.withPort(s.broker, s.clientId, s.port)
    : (MqttServerClient.withPort(s.wsUrl, s.clientId, s.port)
        ..useWebSocket = true
        ..websocketProtocols = MqttClientConstants.protocolsSingleDefault); // plan D11

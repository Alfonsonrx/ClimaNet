import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import 'persist.dart';

/// Android and Windows: plain MQTT over TCP (008 D12).
MqttClient makeClient(Settings s) => MqttServerClient.withPort(s.broker, s.clientId, s.port);

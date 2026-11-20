@TestOn('browser')
library;

import 'package:climanet/mqtt_client_web.dart';
import 'package:climanet/persist.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('008 FR-5.a FR-5.b the browser client speaks MQTT over wss://broker/path on the picked port', () {
    final c = makeClient(const Settings(
        broker: 'broker.emqx.io', port: 8084, clientId: 'climanet-web-0000', transport: Transport.wss));
    expect(c.server, 'wss://broker.emqx.io/mqtt');
    expect(c.port, 8084);
    expect(c.clientIdentifier, 'climanet-web-0000');
  });
}

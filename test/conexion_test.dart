import 'package:climanet/persist.dart';
import 'package:climanet/screens/conexion.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:climanet/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Settings> connects;
  late List<Settings> saves;
  late List<(String, String, bool)> published;
  late int disconnects;
  late ClimaStore store;

  setUp(() {
    connects = [];
    saves = [];
    published = [];
    disconnects = 0;
    store =
        ClimaStore(
            publish: (t, p, r) => published.add((t, p, r)),
            connect: connects.add,
            disconnect: () => disconnects++,
            saveSettings: saves.add,
            settings: const Settings(
              broker: 'b.example.com',
              port: 1883,
              clientId: 'x',
            ),
            clock: () => DateTime(2026, 11, 19, 21, 12),
          )
          ..register(const TopicDef('t/sub', TopicDir.sub))
          ..register(const TopicDef('t/pub', TopicDir.pub, retain: true));
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: Scaffold(body: ConexionScreen(store: store)),
      ),
    );
  }

  Future<void> connected(WidgetTester tester) async {
    store.onConnecting();
    store.onConnected();
    await tester.pump();
  }

  Finder field(int i) => find.byType(TextField).at(i);

  Future<void> tapConectar(WidgetTester tester) async {
    await tester.tap(find.text('[ CONECTAR ]'));
    await tester.pump();
  }

  Finder stat(String text) => find.textContaining(text, findRichText: true);

  Color statusColor(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style!.color!;

  testWidgets('002 FR-1.b Conectar saves and connects with the fields shown', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.enterText(field(0), 'b2.example.com');
    await tester.enterText(field(1), '1884');
    await tester.enterText(field(2), 'y');
    await tapConectar(tester);
    for (final list in [saves, connects]) {
      expect(list, hasLength(1));
      expect(list.single.broker, 'b2.example.com');
      expect(list.single.port, 1884);
      expect(list.single.clientId, 'y');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    '002 FR-1.c invalid port shows Puerto inválido and does not connect',
    (tester) async {
      await pumpScreen(tester);
      await tester.enterText(field(1), 'abc');
      await tapConectar(tester);
      expect(connects, isEmpty);
      expect(find.text('Puerto inválido'), findsOneWidget);

      await tester.enterText(field(1), '1883');
      await tester.enterText(field(1), '70000');
      await tapConectar(tester);
      expect(connects, isEmpty);
      expect(saves, isEmpty);
      expect(find.text('Puerto inválido'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    '002 FR-1.d empty broker shows Ingresa un broker and does not connect',
    (tester) async {
      await pumpScreen(tester);
      await tester.enterText(field(0), '');
      await tapConectar(tester);
      expect(connects, isEmpty);
      expect(find.text('Ingresa un broker'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    '002 FR-1.g editing fields while connected changes nothing until Conectar',
    (tester) async {
      await pumpScreen(tester);
      await connected(tester);
      await tester.enterText(field(0), 'other.example.com');
      await tester.pump();
      expect(connects, isEmpty);
      expect(saves, isEmpty);
      expect(find.text('● CONECTADO'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    '002 FR-2.i connected shows green ● CONECTADO and [ DESCONECTAR ]',
    (tester) async {
      await pumpScreen(tester);
      await connected(tester);
      expect(find.text('● CONECTADO'), findsOneWidget);
      expect(statusColor(tester, '● CONECTADO'), C.green);
      expect(find.text('[ CONECTAR ]'), findsNothing);
      await tester.tap(find.text('[ DESCONECTAR ]'));
      await tester.pump();
      expect(disconnects, 1);
      expect(find.text('● DESCONECTADO'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    '002 FR-2.j disconnected shows red ● DESCONECTADO, [ CONECTAR ] and dashes',
    (tester) async {
      await pumpScreen(tester);
      expect(find.text('● DESCONECTADO'), findsOneWidget);
      expect(statusColor(tester, '● DESCONECTADO'), C.red);
      expect(find.text('[ CONECTAR ]'), findsOneWidget);
      expect(find.text('[ DESCONECTAR ]'), findsNothing);
      for (final text in ['lat --', 'rx --', 'desde --']) {
        expect(stat(text), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    '002 FR-2.k connecting shows ◌ CONECTANDO… with [ CONECTAR ] disabled',
    (tester) async {
      await pumpScreen(tester);
      store.onConnecting();
      await tester.pump();
      expect(find.text('◌ CONECTANDO…'), findsOneWidget);
      expect(statusColor(tester, '◌ CONECTANDO…'), C.muted);
      final button = tester.widget<TermButton>(
        find.widgetWithText(TermButton, '[ CONECTAR ]'),
      );
      expect(button.onPressed, isNull);
      await tester.tap(find.text('[ CONECTAR ]'), warnIfMissed: false);
      expect(connects, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    '002 FR-2.l latency is dash until the first ping, then whole ms',
    (tester) async {
      await pumpScreen(tester);
      await connected(tester);
      expect(stat('lat --'), findsOneWidget);
      store.onLatency(48);
      await tester.pump();
      expect(stat('lat 48ms'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('002 FR-2.e messages are shown with thousands separator', (
    tester,
  ) async {
    await pumpScreen(tester);
    await connected(tester);
    for (var i = 0; i < 1204; i++) {
      store.onMessage('t/sub', 'x');
    }
    await tester.pump();
    expect(stat('rx 1.204'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('002 FR-2.f since shows the connection time as HH:MM', (
    tester,
  ) async {
    await pumpScreen(tester);
    await connected(tester);
    expect(stat('desde 21:12'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    '002 FR-2.g failed attempt shows No se pudo conectar a broker:port',
    (tester) async {
      await pumpScreen(tester);
      store.onConnecting();
      store.onDisconnected('refused');
      await tester.pump();
      expect(
        find.text('No se pudo conectar a b.example.com:1883'),
        findsOneWidget,
      );
      expect(find.text('● DESCONECTADO'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    '002 FR-5.i terminal shows the newest 10 lines oldest first, then \$ and █',
    (tester) async {
      await pumpScreen(tester);
      for (var i = 0; i < 12; i++) {
        store.onMessage('t/sub', 'v$i');
      }
      await tester.pump();
      expect(find.text('v0'), findsNothing);
      expect(find.text('v1'), findsNothing);
      double y(String t) => tester.getTopLeft(find.text(t)).dy;
      for (var i = 2; i < 11; i++) {
        expect(y('v$i'), lessThan(y('v${i + 1}')));
      }
      expect(find.text('\$'), findsOneWidget);
      expect(find.text('█'), findsOneWidget);
      expect(y('\$'), greaterThan(y('v11')));
      expect(y('█'), closeTo(y('\$'), 2));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('006 FR-2.a Conexión shows the topics row with the prefix and [EDIT]', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.text('climanet/* · 8'), findsOneWidget);
    expect(find.text('[EDIT]'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    store = ClimaStore(
      publish: (t, p, r) {},
      connect: (_) {},
      disconnect: () {},
      saveSettings: (_) {},
      settings: const Settings(broker: 'b', port: 1883, clientId: 'x'),
      topics: TopicSet.defaults.withPrefix('e2/'),
    );
    await pumpScreen(tester);
    expect(find.text('e2/* · 8'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('006 FR-2.b tapping the topics row opens TOPICS.CONF', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.tap(find.text('[EDIT]'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('TOPICS.CONF'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('001 FR-3.c Conexión targets meet 44×44', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await connected(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  group('008 transport rows', () {
    Future<ClimaStore> pumpWith(WidgetTester tester,
        {bool web = false, bool https = false, Settings? settings}) async {
      final st = ClimaStore(
        publish: (_, _, _) {},
        connect: connects.add,
        disconnect: () {},
        saveSettings: saves.add,
        settings: settings ?? const Settings(broker: 'broker.emqx.io', port: 1883, clientId: 'x'),
        clock: () => DateTime(2026, 11, 20, 21, 12),
        web: web,
        https: https,
      );
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: appTheme(), home: Scaffold(body: ConexionScreen(store: st))));
      return st;
    }

    const wss = Settings(broker: 'broker.emqx.io', port: 8084, clientId: 'x', transport: Transport.wss);
    String portText(WidgetTester t) => t.widget<TextField>(field(1)).controller!.text;
    Future<void> pick(WidgetTester t, String label) async {
      await t.tap(find.text(label));
      await t.pump();
    }

    testWidgets('008 FR-2.a installed: "transporte" between "broker" and "puerto", TCP WS WSS', (tester) async {
      await pumpWith(tester);
      double y(String label) => tester.getTopLeft(find.text(label)).dy;
      expect(y('broker'), lessThan(y('transporte')));
      expect(y('transporte'), lessThan(y('puerto')));
      for (final t in ['TCP', 'WS', 'WSS']) {
        expect(find.text(t), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('008 FR-2.b browser: WS and WSS only; installed has TCP', (tester) async {
      await pumpWith(tester, web: true, settings: wss);
      expect(find.text('TCP'), findsNothing);
      expect(find.text('WS'), findsOneWidget);
      expect(find.text('WSS'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('008 FR-2.c WSS shows a "ruta" field under "puerto" reading /mqtt', (tester) async {
      await pumpWith(tester, settings: wss);
      expect(find.text('ruta'), findsOneWidget);
      expect(tester.getTopLeft(find.text('ruta')).dy, greaterThan(tester.getTopLeft(find.text('puerto')).dy));
      expect(tester.widget<TextField>(field(2)).controller!.text, '/mqtt');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('008 FR-2.d TCP hides "ruta"; picking WS shows it, TCP hides it again', (tester) async {
      await pumpWith(tester);
      expect(find.text('ruta'), findsNothing);
      await pick(tester, 'WS');
      expect(find.text('ruta'), findsOneWidget);
      await pick(tester, 'TCP');
      expect(find.text('ruta'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('008 FR-2.e a pick fills the known broker\'s port; another broker\'s is left alone', (tester) async {
      await pumpWith(tester);
      await pick(tester, 'WSS');
      expect(portText(tester), '8084');
      await pick(tester, 'WS');
      expect(portText(tester), '8083');
      await tester.enterText(field(0), 'b.example.com');
      await pick(tester, 'WSS');
      expect(portText(tester), '8083');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('008 FR-2.f ruta "mqtt" → Ruta inválida, no connect; TCP ignores the ruta', (tester) async {
      await pumpWith(tester, settings: wss);
      await tester.enterText(field(2), 'mqtt');
      await tapConectar(tester);
      expect(find.text('Ruta inválida'), findsOneWidget);
      expect(connects, isEmpty);
      await pick(tester, 'TCP');
      await tapConectar(tester);
      expect(connects.single.transport, Transport.tcp);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('008 FR-2.g https page, WS → "Página https: usa WSS" under transporte, no connect', (tester) async {
      await pumpWith(tester, web: true, https: true, settings: wss);
      await pick(tester, 'WS');
      await tapConectar(tester);
      expect(find.text('Página https: usa WSS'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Página https: usa WSS')).dy,
          lessThan(tester.getTopLeft(find.text('puerto')).dy));
      expect(connects, isEmpty);
      await pick(tester, 'WSS');
      await tapConectar(tester);
      expect(connects.single.transport, Transport.wss);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('008 FR-3.e connected: picking WS changes nothing until Conectar', (tester) async {
      final st = await pumpWith(tester, settings: wss);
      st
        ..onConnecting()
        ..onConnected();
      await tester.pump();
      await pick(tester, 'WS');
      expect(connects, isEmpty);
      expect(saves, isEmpty);
      expect(st.settings.transport, Transport.wss);
      expect(find.text('● CONECTADO'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}

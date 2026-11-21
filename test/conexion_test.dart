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

  testWidgets('008 FR-2.n no transport or ruta rows: broker, puerto and client ID only, puerto editable', (tester) async {
    await pumpScreen(tester);
    for (final t in ['transporte', 'Transporte', 'ruta', 'Ruta', 'TCP', 'WS', 'WSS']) {
      expect(find.text(t), findsNothing, reason: t);
    }
    for (final t in ['broker', 'puerto', 'client_id']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    await tester.enterText(field(1), '8883');
    await tapConectar(tester);
    expect(connects.single.port, 8883);
  });
}

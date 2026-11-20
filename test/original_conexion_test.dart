import 'package:climanet/original/conexion.dart';
import 'package:climanet/original/theme.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/screens/conexion.dart' as tech;
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart' show appTheme;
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
        theme: originalTheme(),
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
    await tester.tap(find.text('Conectar'));
    await tester.pump();
  }

  String stat(WidgetTester tester, String label) {
    final column = find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first;
    return tester
        .widgetList<Text>(
          find.descendant(of: column, matching: find.byType(Text)),
        )
        .last
        .data!;
  }

  List<String> topicRow(WidgetTester tester, String name) {
    final row = find
        .ancestor(of: find.text(name), matching: find.byType(Row))
        .first;
    return tester
        .widgetList<Text>(find.descendant(of: row, matching: find.byType(Text)))
        .map((t) => t.data!)
        .toList();
  }

  testWidgets('007 FR-2.b 002 FR-1.b Conectar saves and connects with the fields shown', (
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
  });

  testWidgets('007 FR-2.b 002 FR-1.c invalid port shows Puerto inválido and does not connect',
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
    },
  );

  testWidgets('007 FR-2.b 002 FR-1.d empty broker shows Ingresa un broker and does not connect',
    (tester) async {
      await pumpScreen(tester);
      await tester.enterText(field(0), '');
      await tapConectar(tester);
      expect(connects, isEmpty);
      expect(find.text('Ingresa un broker'), findsOneWidget);
    },
  );

  testWidgets('007 FR-2.b 002 FR-1.g editing fields while connected changes nothing until Conectar',
    (tester) async {
      await pumpScreen(tester);
      await connected(tester);
      await tester.enterText(field(0), 'other.example.com');
      await tester.pump();
      expect(connects, isEmpty);
      expect(saves, isEmpty);
      expect(find.text('b.example.com:1883'), findsOneWidget);
      expect(find.text('Conectado'), findsOneWidget);
    },
  );

  testWidgets('007 FR-2.b 002 FR-2.a connected shows Conectado, broker:port, Desconectar',
    (tester) async {
      await pumpScreen(tester);
      await connected(tester);
      expect(find.text('Conectado'), findsOneWidget);
      expect(find.text('b.example.com:1883'), findsOneWidget);
      expect(find.text('Conectar'), findsNothing);
      await tester.tap(find.text('Desconectar'));
      await tester.pump();
      expect(disconnects, 1);
      expect(find.text('Desconectado'), findsOneWidget);
    },
  );

  testWidgets('007 FR-2.b 002 FR-2.b disconnected shows Desconectado, Conectar and dashes',
    (tester) async {
      await pumpScreen(tester);
      expect(find.text('Desconectado'), findsOneWidget);
      expect(find.text('Conectar'), findsOneWidget);
      expect(find.text('Desconectar'), findsNothing);
      for (final label in ['Latencia', 'Mensajes', 'Desde']) {
        expect(stat(tester, label), oDash);
      }
    },
  );

  testWidgets('007 FR-2.b 002 FR-2.c connecting shows Conectando… with Conectar disabled',
    (tester) async {
      await pumpScreen(tester);
      store.onConnecting();
      await tester.pump();
      expect(find.text('Conectando…'), findsOneWidget);
      final button = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Conectar'),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
      expect(button.onPressed, isNull);
      await tester.tap(find.text('Conectar'), warnIfMissed: false);
      expect(connects, isEmpty);
    },
  );

  testWidgets('007 FR-2.b 002 FR-2.d latency is a dash until the first ping, then whole ms',
    (tester) async {
      await pumpScreen(tester);
      await connected(tester);
      expect(stat(tester, 'Latencia'), oDash);
      store.onLatency(48);
      await tester.pump();
      expect(stat(tester, 'Latencia'), '48 ms');
    },
  );

  testWidgets('007 FR-2.b 002 FR-2.e messages are shown with thousands separator', (
    tester,
  ) async {
    await pumpScreen(tester);
    await connected(tester);
    for (var i = 0; i < 1204; i++) {
      store.onMessage('t/sub', 'x');
    }
    await tester.pump();
    expect(stat(tester, 'Mensajes'), '1.204');
  });

  testWidgets('007 FR-2.b 002 FR-2.f since shows the connection time as HH:MM', (
    tester,
  ) async {
    await pumpScreen(tester);
    await connected(tester);
    expect(stat(tester, 'Desde'), '21:12');
  });

  testWidgets('007 FR-2.b 002 FR-2.g failed attempt shows No se pudo conectar a broker:port',
    (tester) async {
      await pumpScreen(tester);
      store.onConnecting();
      store.onDisconnected('refused');
      await tester.pump();
      expect(
        find.text('No se pudo conectar a b.example.com:1883'),
        findsOneWidget,
      );
      expect(find.text('Desconectado'), findsOneWidget);
    },
  );

  testWidgets('007 FR-2.b 002 FR-3.a lists topics in declared order with SUB/PUB chips', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(topicRow(tester, 't/sub'), ['SUB', 't/sub', oDash]);
    expect(topicRow(tester, 't/pub'), ['PUB', 't/pub', oDash]);
    expect(
      tester.getTopLeft(find.text('t/sub')).dy,
      lessThan(tester.getTopLeft(find.text('t/pub')).dy),
    );
  });

  testWidgets('007 FR-2.b 002 FR-3.b connected shows last received and last published payloads',
    (tester) async {
      await pumpScreen(tester);
      await connected(tester);
      store.onMessage('t/sub', 'x1');
      store.publishFor('t/pub', 'y1');
      await tester.pump();
      expect(topicRow(tester, 't/sub').last, 'x1');
      expect(topicRow(tester, 't/pub').last, 'y1');
    },
  );

  testWidgets('007 FR-2.b 002 FR-3.c disconnected shows a dash as every topic value', (
    tester,
  ) async {
    await pumpScreen(tester);
    await connected(tester);
    store.onMessage('t/sub', 'x1');
    store.publishFor('t/pub', 'y1');
    store.onDisconnected();
    await tester.pump();
    expect(find.text('x1'), findsNothing);
    expect(find.text('y1'), findsNothing);
    expect(topicRow(tester, 't/sub').last, oDash);
    expect(topicRow(tester, 't/pub').last, oDash);
  });

  testWidgets('007 FR-2.b 002 FR-3.d topic without payload shows a dash', (tester) async {
    await pumpScreen(tester);
    await connected(tester);
    expect(topicRow(tester, 't/sub').last, oDash);
  });

  testWidgets('007 FR-2.b 001 FR-3.c Conexión targets meet 44×44', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await connected(tester);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('007 FR-2.b 006 FR-1.b a renamed topic shows its new full name', (tester) async {
    store
      ..registerReadings()
      ..registerGate()
      ..applyTopics(TopicSet.defaults.withPrefix('lab/'));
    await pumpScreen(tester);
    expect(find.text('lab/temperatura'), findsOneWidget);
    expect(find.text('climanet/temperatura'), findsNothing);
    await tester.scrollUntilVisible(find.text('lab/compuerta/umbral'), 200, scrollable: find.byType(Scrollable).first);
    expect(topicRow(tester, 'lab/compuerta/umbral').first, 'PUB'); // 004 plan §3 at the tag: listed as PUB
  });

  testWidgets('007 FR-3.a "Editar" beside the TÓPICOS header', (tester) async {
    await pumpScreen(tester);
    final header = tester.getRect(find.text('TÓPICOS'));
    final edit = tester.getRect(find.text('Editar'));
    expect(edit.center.dy, closeTo(header.center.dy, 4));
    expect(edit.left, greaterThan(header.right));
  });

  testWidgets('007 FR-2.f "Editar" opens the original editor, not TOPICS.CONF', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Tópicos MQTT'), findsOneWidget);
    expect(find.text('TOPICS.CONF'), findsNothing);
  });

  testWidgets('008 FR-2.k Original: Transporte and Ruta rows with the choices, port filling and checks',
      (tester) async {
    Future<ClimaStore> pumpWith({bool web = false, bool https = false}) async {
      final st = ClimaStore(
        publish: (_, _, _) {},
        connect: connects.add,
        disconnect: () {},
        saveSettings: saves.add,
        settings: const Settings(broker: 'broker.emqx.io', port: 1883, clientId: 'x', style: AppStyle.original),
        web: web,
        https: https,
      );
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
          MaterialApp(theme: originalTheme(), home: Scaffold(body: ConexionScreen(store: st))));
      return st;
    }

    Future<void> pick(String label) async {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    double y(String text) => tester.getTopLeft(find.text(text)).dy;

    // Installed: TCP, WS, WSS between Broker and Puerto; no Ruta over TCP.
    await pumpWith();
    expect(y('Broker'), lessThan(y('Transporte')));
    expect(y('Transporte'), lessThan(y('Puerto')));
    for (final t in ['TCP', 'WS', 'WSS']) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.text('Ruta'), findsNothing);

    // A pick fills the known broker's port and shows Ruta under Puerto.
    await pick('WSS');
    expect(tester.widget<TextField>(field(1)).controller!.text, '8084');
    expect(y('Ruta'), greaterThan(y('Puerto')));
    expect(tester.widget<TextField>(field(2)).controller!.text, '/mqtt');

    // Ruta check.
    await tester.enterText(field(2), 'mqtt');
    await tapConectar(tester);
    expect(find.text('Ruta inválida'), findsOneWidget);
    expect(connects, isEmpty);

    // Browser: no TCP; https page refuses WS.
    await pumpWith(web: true, https: true);
    expect(find.text('TCP'), findsNothing);
    await pick('WS');
    expect(tester.widget<TextField>(field(1)).controller!.text, '8083');
    await tapConectar(tester);
    expect(find.text('Página https: usa WSS'), findsOneWidget);
    expect(connects, isEmpty);
    await pick('WSS');
    await tapConectar(tester);
    expect(connects.single.transport, Transport.wss);

    // Tech shows its own rows, not the Original ones.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(theme: appTheme(), home: Scaffold(body: tech.ConexionScreen(store: store))));
    expect(find.text('Transporte'), findsNothing);
    expect(find.text('transporte'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}

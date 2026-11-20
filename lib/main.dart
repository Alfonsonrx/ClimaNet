import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'mqtt_link.dart';
import 'persist.dart';
import 'screens/compuerta.dart';
import 'screens/conexion.dart';
import 'screens/historial.dart';
import 'screens/panel.dart';
import 'store.dart';
import 'theme.dart';
import 'top_bar.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationSupportDirectory();
  dir.createSync(recursive: true);
  final link = MqttLink();
  final store = link.store = ClimaStore(
    publish: link.publish,
    connect: link.connect,
    disconnect: link.disconnect,
    saveSettings: (s) => saveSettings(dir, s),
    settings: loadSettings(dir),
    topics: loadTopics(dir),
    saveTopics: (s) => saveTopics(dir, s),
    resubscribe: link.resubscribe,
    history: loadHistory(dir),
  )
    ..registerReadings()
    ..registerGate();
  void save() => saveHistory(dir, store.history);
  Timer.periodic(const Duration(minutes: 1), (_) => save());
  AppLifecycleListener(onPause: save, onDetach: save);
  runApp(ClimaApp(
    top: (i, goTo) => TopBar(store: store, index: i, goTo: goTo),
    screens: (goTo) => [
      PanelScreen(store: store, goTo: goTo, gateBox: GateBox(store: store, goTo: goTo)),
      HistorialScreen(store: store),
      CompuertaScreen(store: store),
      ConexionScreen(store: store),
    ],
  ));
  link.connect(store.settings);
}

class ClimaApp extends StatelessWidget {
  const ClimaApp({super.key, this.screens = _placeholders, this.top});
  final List<Widget> Function(ValueChanged<int> goTo) screens;
  final Widget Function(int index, ValueChanged<int> goTo)? top;
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ClimaNet',
        theme: appTheme(),
        home: Shell(screens: screens, top: top),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.screens, this.top});
  final List<Widget> Function(ValueChanged<int> goTo) screens;
  final Widget Function(int index, ValueChanged<int> goTo)? top;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;
  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();
    screens = widget.screens(goTo);
  }

  void goTo(int i) => setState(() => index = i);

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: C.bg,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Scaffold(
              body: SafeArea(
                child: Column(children: [
                  if (widget.top != null) widget.top!(index, goTo),
                  Expanded(child: IndexedStack(index: index, children: screens)),
                ]),
              ),
              bottomNavigationBar: SafeArea(top: false, child: TermNav(index: index, onTap: goTo)),
            ),
          ),
        ),
      );
}

List<Widget> _placeholders(ValueChanged<int> goTo) => const [
      _TabPlaceholder('estación meteorológica iot', 'PANEL_EN_VIVO'),
      _TabPlaceholder('lecturas recibidas por mqtt', 'HISTORIAL'),
      _TabPlaceholder('servomotor controlado por distancia', 'COMPUERTA'),
      _TabPlaceholder('mismo broker que la estación', 'CONEXIÓN_MQTT'),
    ];

class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder(this.comment, this.title);
  final String comment;
  final String title;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: TitleBlock(comment: comment, title: title),
      );
}

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'mqtt_link.dart';
import 'persist.dart';
import 'screens/conexion.dart';
import 'store.dart';
import 'theme.dart';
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
  );
  runApp(ClimaApp(
    screens: (goTo) => [
      for (final t in ['Panel', 'Historial', 'Compuerta']) _TabPlaceholder(t),
      ConexionScreen(store: store),
    ],
  ));
  link.connect(store.settings);
}

class ClimaApp extends StatelessWidget {
  const ClimaApp({super.key, this.screens = _placeholders});
  final List<Widget> Function(ValueChanged<int> goTo) screens;
  @override
  Widget build(BuildContext context) =>
      MaterialApp(title: 'ClimaNet', theme: appTheme(), home: Shell(screens: screens));
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.screens});
  final List<Widget> Function(ValueChanged<int> goTo) screens;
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
              body: SafeArea(child: IndexedStack(index: index, children: screens)),
              bottomNavigationBar: NavigationBar(
                selectedIndex: index,
                onDestinationSelected: goTo,
                destinations: const [
                  NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Panel'),
                  NavigationDestination(icon: Icon(Icons.show_chart), label: 'Historial'),
                  NavigationDestination(icon: GateIcon(size: 20), label: 'Compuerta'),
                  NavigationDestination(icon: Icon(Icons.wifi), label: 'Conexión'),
                ],
              ),
            ),
          ),
        ),
      );
}

List<Widget> _placeholders(ValueChanged<int> goTo) => [
      for (final t in ['Panel', 'Historial', 'Compuerta', 'Conexión']) _TabPlaceholder(t),
    ];

class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Text(title, style: grotesk(26, letterSpacing: -0.52)),
      );
}

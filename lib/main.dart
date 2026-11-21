import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'blobs.dart';
import 'layout.dart';
import 'mqtt_link.dart';
import 'original/compuerta.dart' as o;
import 'original/conexion.dart' as o;
import 'original/historial.dart' as o;
import 'original/panel.dart' as o;
import 'original/theme.dart' show grotesk, originalTheme;
import 'original/widgets.dart' show GateIcon, OriginalRail;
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
  final blobs = await openBlobs();
  final link = MqttLink();
  late final ClimaStore store;
  void saved(bool ok) {
    if (!ok) store.onSaveFailed(); // 008 FR-4.c–d: log once, keep it in memory
  }
  store = link.store = ClimaStore(
    publish: link.publish,
    connect: link.connect,
    disconnect: link.disconnect,
    saveSettings: (s) => saved(saveSettings(blobs, s, web: kIsWeb)),
    settings: loadSettings(blobs, web: kIsWeb),
    topics: loadTopics(blobs),
    saveTopics: (s) => saved(saveTopics(blobs, s)),
    resubscribe: link.resubscribe,
    history: loadHistory(blobs),
    web: kIsWeb,
  )
    ..registerReadings()
    ..registerGate();
  void save() => saved(saveHistory(blobs, store.history));
  Timer.periodic(const Duration(minutes: 1), (_) => save());
  AppLifecycleListener(onPause: save, onDetach: save, onHide: save); // onHide: a browser tab hidden or closed (FR-4.b)
  runApp(ClimaApp(
    store: store,
    top: (i, goTo) => TopBar(store: store, index: i, goTo: goTo),
    screens: (goTo) => [
      PanelScreen(store: store, goTo: goTo, gateBox: GateBox(store: store, goTo: goTo)),
      HistorialScreen(store: store),
      CompuertaScreen(store: store),
      ConexionScreen(store: store),
    ],
    originalScreens: (goTo) => [
      o.PanelScreen(store: store, goTo: goTo),
      o.HistorialScreen(store: store),
      o.CompuertaScreen(store: store),
      o.ConexionScreen(store: store),
    ],
  ));
  link.connect(store.settings);
}

class ClimaApp extends StatefulWidget {
  const ClimaApp({
    super.key,
    this.store,
    this.screens = _placeholders,
    this.top,
    this.originalScreens = _originalPlaceholders,
  });

  /// Its `settings.style` picks the look (007 FR-1.c); none → Tech.
  final ClimaStore? store;
  final List<Widget> Function(ValueChanged<int> goTo) screens;
  final Widget Function(int index, ValueChanged<int> goTo)? top;
  final List<Widget> Function(ValueChanged<int> goTo) originalScreens;
  @override
  State<ClimaApp> createState() => _ClimaAppState();
}

class _ClimaAppState extends State<ClimaApp> {
  AppStyle get _style => widget.store?.settings.style ?? AppStyle.tech;
  late AppStyle style = _style;

  // The store notifies on every message; rebuild only when the style changes.
  void _changed() {
    if (_style != style) setState(() => style = _style);
  }

  @override
  void initState() {
    super.initState();
    widget.store?.addListener(_changed);
  }

  @override
  void dispose() {
    widget.store?.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tech = style == AppStyle.tech;
    return MaterialApp(
      title: 'ClimaNet',
      theme: tech ? appTheme() : originalTheme(),
      home: Shell(
        screens: tech ? widget.screens : widget.originalScreens,
        top: tech ? widget.top : null,
        nav: tech ? _techNav : _originalNav,
        rail: tech ? _techRail : _originalRail, // both by size class (009 FR-2, 010 FR-2)
      ),
    );
  }
}

Widget _techNav(int index, ValueChanged<int> goTo) =>
    SafeArea(top: false, child: TermNav(index: index, onTap: goTo));

Widget _techRail(int index, ValueChanged<int> goTo) => TermNav(index: index, onTap: goTo, axis: Axis.vertical);

Widget _originalRail(int index, ValueChanged<int> goTo) => OriginalRail(index: index, onTap: goTo);

// 001 FR-2.a at the tag (007 FR-2.a).
// 010 FR-5.a: its tabs' ink regions point only on the web and the innermost region wins, so a
// see-through region on top gives the four tabs, which fill the bar, the pointing hand; taps pass through.
Widget _originalNav(int index, ValueChanged<int> goTo) => Stack(children: [
      NavigationBar(
        selectedIndex: index,
        onDestinationSelected: goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Panel'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'Historial'),
          NavigationDestination(icon: GateIcon(size: 20), label: 'Compuerta'),
          NavigationDestination(icon: Icon(Icons.wifi), label: 'Conexión'),
        ],
      ),
      const Positioned.fill(
        child: MouseRegion(cursor: SystemMouseCursors.click, hitTestBehavior: HitTestBehavior.translucent),
      ),
    ]);

class Shell extends StatefulWidget {
  const Shell({super.key, required this.screens, this.top, this.nav = _techNav, this.rail});
  final List<Widget> Function(ValueChanged<int> goTo) screens;
  final Widget Function(int index, ValueChanged<int> goTo)? top;
  final Widget Function(int index, ValueChanged<int> goTo) nav;

  /// From medium up, drawn on the left instead of [nav] (009 FR-2.b, 010 FR-2.b); under [top] when there
  /// is one, else the full height. None: [nav] at the bottom at every width.
  final Widget Function(int index, ValueChanged<int> goTo)? rail;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;
  late List<Widget> screens = widget.screens(goTo);

  // A style switch hands in the other screen set: rebuild it, keep the tab (007 FR-1.d, plan D3).
  @override
  void didUpdateWidget(Shell old) {
    super.didUpdateWidget(old);
    if (old.screens != widget.screens) screens = widget.screens(goTo);
  }

  void goTo(int i) => setState(() => index = i);

  // Moves the screens and their state when the tree changes shape across a size class (009 plan D5).
  final _stack = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final stack = IndexedStack(key: _stack, index: index, children: screens);
    final side = widget.rail != null && sizeClass(context) != SizeClass.compact;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          if (widget.top != null) widget.top!(index, goTo),
          Expanded(
            child: side
                ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    widget.rail!(index, goTo),
                    Expanded(child: stack),
                  ])
                : stack,
          ),
        ]),
      ),
      bottomNavigationBar: side ? null : widget.nav(index, goTo),
    );
  }
}

List<Widget> _placeholders(ValueChanged<int> goTo) => const [
      _TabPlaceholder('estación meteorológica iot', 'PANEL_EN_VIVO'),
      _TabPlaceholder('lecturas recibidas por mqtt', 'HISTORIAL'),
      _TabPlaceholder('servomotor controlado por distancia', 'COMPUERTA'),
      _TabPlaceholder('mismo broker que la estación', 'CONEXIÓN_MQTT'),
    ];

List<Widget> _originalPlaceholders(ValueChanged<int> goTo) => [
      for (final t in ['Panel', 'Historial', 'Compuerta', 'Conexión'])
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          child: Text(t, style: grotesk(26, letterSpacing: -0.52)),
        ),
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

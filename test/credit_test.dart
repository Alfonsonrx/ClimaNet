import 'package:climanet/original/compuerta.dart' as o;
import 'package:climanet/original/conexion.dart' as o;
import 'package:climanet/original/historial.dart' as o;
import 'package:climanet/original/panel.dart' as o;
import 'package:climanet/original/theme.dart';
import 'package:climanet/persist.dart';
import 'package:climanet/screens/compuerta.dart';
import 'package:climanet/screens/conexion.dart';
import 'package:climanet/screens/historial.dart';
import 'package:climanet/screens/panel.dart';
import 'package:climanet/store.dart';
import 'package:climanet/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'original_fonts.dart';

void main() {
  ClimaStore store() => ClimaStore(
        publish: (t, p, r) {},
        connect: (_) {},
        disconnect: () {},
        saveSettings: (_) {},
        settings: const Settings(broker: 'b.example.com', port: 1883, clientId: 'c'),
        clock: () => DateTime(2026, 12, 16, 12),
      )
        ..registerReadings()
        ..registerGate();

  Future<void> expectCredit(WidgetTester tester, ThemeData theme, Widget screen, String text) async {
    await loadOriginalFonts();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: theme, home: Scaffold(body: screen)));
    expect(find.text(text), findsOneWidget);
  }

  final tech = <String, Widget Function(ClimaStore)>{
    'Panel': (s) => PanelScreen(store: s, goTo: (_) {}),
    'Historial': (s) => HistorialScreen(store: s),
    'Compuerta': (s) => CompuertaScreen(store: s),
    'Conexión': (s) => ConexionScreen(store: s),
  };
  final original = <String, Widget Function(ClimaStore)>{
    'Panel': (s) => o.PanelScreen(store: s, goTo: (_) {}),
    'Historial': (s) => o.HistorialScreen(store: s),
    'Compuerta': (s) => o.CompuertaScreen(store: s),
    'Conexión': (s) => o.ConexionScreen(store: s),
  };

  for (final tab in tech.entries) {
    testWidgets('the Tech ${tab.key} tab credits the developer', (tester) async {
      await expectCredit(tester, appTheme(), tab.value(store()),
          '// desarrollado por Damián "Nerox" Contreras Orellana');
    });
  }
  for (final tab in original.entries) {
    testWidgets('the Original ${tab.key} tab credits the developer', (tester) async {
      await expectCredit(tester, originalTheme(), tab.value(store()),
          'Desarrollado por Damián "Nerox" Contreras Orellana');
    });
  }
}

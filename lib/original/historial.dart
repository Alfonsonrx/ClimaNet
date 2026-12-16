import 'package:flutter/material.dart';

import '../format.dart';
import '../layout.dart';
import '../history.dart';
import '../store.dart';
import 'theme.dart';
import 'widgets.dart';

const _ranges = [(HistRange.h1, 'Última hora'), (HistRange.h24, '24 horas'), (HistRange.d7, '7 días')];

/// 005 FR-2.d at the tag.
List<String> _xLabels(HistRange r, DateTime now) => switch (r) {
      HistRange.h1 => const ['-60 min', '-45', '-30', '-15', 'Ahora'],
      HistRange.h24 => [
          for (final back in [24, 18, 12, 6]) '${now.subtract(Duration(hours: back)).hour.toString().padLeft(2, '0')}:00',
          'Ahora',
        ],
      HistRange.d7 => [for (var i = 6; i >= 0; i--) oWeekday(DateTime(now.year, now.month, now.day - i))],
    };

/// Tab 1 in the Original style (007 FR-2.e, 005 plan §3 at the tag).
class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key, required this.store});
  final ClimaStore store;

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  HistRange range = HistRange.h24;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final now = widget.store.clock();
          final q = widget.store.history.query(range, now);
          final x = _xLabels(range, now);
          Widget tile(String label, int n) => Expanded(
                child: AppCard(
                  radius: 16,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                    FittedBox( // the whole label, shrunk if the tile is narrow
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(label, maxLines: 1, style: inter(12, color: O.muted)),
                    ),
                    Text(thousands(n), style: grotesk(22, color: O.ink)),
                  ]),
                ),
              );
          return ScreenBody(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12), // 010 D4
            child: TwoColumns( // 010 FR-3.c
              spacing: 12,
              top: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                  Text('Historial', style: grotesk(26, letterSpacing: -0.52, color: O.ink)),
                  Text('Lecturas recibidas desde el broker MQTT', style: inter(13, color: O.muted)),
                ]),
                PillSegmented<HistRange>(
                  options: _ranges,
                  selected: range,
                  onChanged: (r) => setState(() => range = r),
                  trackColor: O.trackAlt,
                  trackRadius: 14,
                  segmentRadius: 10,
                ),
                Row(spacing: 12, children: [tile('Mensajes recibidos', q.msgs), tile('Aperturas de compuerta', q.opens)]),
              ],
              left: [
                _ChartCard(
                  icon: Icons.device_thermostat,
                  title: 'Temperatura',
                  unit: '°C',
                  color: O.orange,
                  values: q.temp,
                  decimals: 1,
                  stats: q.tempStats,
                  x: x,
                  semantics: 'Gráfico de temperatura',
                ),
              ],
              right: [
                _ChartCard(
                  icon: Icons.water_drop_outlined,
                  title: 'Humedad',
                  unit: '%',
                  color: O.blue,
                  values: q.hum,
                  decimals: 0,
                  stats: q.humStats,
                  x: x,
                  semantics: 'Gráfico de humedad',
                ),
              ],
              bottom: const [Credit()],
            ),
          );
        },
      );
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.icon,
    required this.title,
    required this.unit,
    required this.color,
    required this.values,
    required this.decimals,
    required this.stats,
    required this.x,
    required this.semantics,
  });
  final IconData icon;
  final String title;
  final String unit;
  final Color color;
  final List<double?> values;
  final int decimals;
  final Stats? stats;
  final List<String> x;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final st = stats;
    final enough = values.any((v) => v != null); // 005 D8: one known slot draws (spec D8)
    Widget stat(String label, double? v) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: inter(11, color: O.muted)),
            Text(oDec1(v), style: grotesk(16, color: O.ink)),
          ]),
        );
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
        Row(spacing: 6, children: [
          Icon(icon, size: 18, color: color),
          Expanded(child: Text(title, style: inter(14, weight: FontWeight.w600, color: color))),
          Text(unit, style: inter(12, color: O.muted)),
        ]),
        if (enough)
          AxisChart(values: values, color: color, decimals: decimals, label: semantics)
        else
          SizedBox(
            height: 106,
            child: Center(child: Text('Sin datos suficientes', style: inter(13, color: O.muted))),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 30),
          child: Row(
            key: const ValueKey('x-labels'),
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (final l in x) Text(l, style: inter(11, color: O.muted))],
          ),
        ),
        Container(
          padding: const EdgeInsets.only(top: 10),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: O.divider))),
          child: Row(children: [stat('Mín', st?.min), stat('Promedio', st?.avg), stat('Máx', st?.max)]),
        ),
      ]),
    );
  }
}

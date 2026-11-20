import 'package:flutter/material.dart';

import '../format.dart';
import '../history.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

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
          final q = widget.store.history.query(range, widget.store.clock()); // re-queried per notification (plan D5)
          final axis = axisLines(q.xLabels).join('\n');
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    const TitleBlock(comment: 'lecturas recibidas por mqtt', title: 'HISTORIAL'),
                    Text.rich(
                      TextSpan(children: [
                        const TextSpan(text: 'rx_msgs '),
                        TextSpan(text: thousands(q.msgs), style: const TextStyle(color: C.text)),
                        const TextSpan(text: ' │ aperturas '),
                        TextSpan(text: thousands(q.opens), style: const TextStyle(color: C.text)),
                      ]),
                      style: mono(11, color: C.muted),
                    ),
                  ],
                ),
                Segmented<HistRange>(
                  options: [for (final r in HistRange.values) (r, r.label)],
                  selected: range,
                  onChanged: (r) => setState(() => range = r),
                  labelOf: (l, selected) => selected ? '[$l]' : l,
                ),
                _ChartBox(legend: '[TEMP] °C', color: C.amber, semantics: 'Gráfico de temperatura', rows: textChart(q.temp, 1), axis: axis),
                _ChartBox(legend: '[HUM] %', color: C.cyan, semantics: 'Gráfico de humedad', rows: textChart(q.hum, 0), axis: axis),
                TermBox(
                  legend: '[RESUMEN]',
                  fill: C.panel,
                  child: _fit(Text(statsTable(q.tempStats, q.humStats).join('\n'), softWrap: false, style: mono(12, height: 1.25))),
                ),
              ],
            ),
          );
        },
      );
}

Widget _fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);

class _ChartBox extends StatelessWidget {
  const _ChartBox({required this.legend, required this.color, required this.semantics, required this.rows, required this.axis});
  final String legend;
  final Color color;
  final String semantics;
  final List<String>? rows;
  final String axis;

  @override
  Widget build(BuildContext context) {
    final rows = this.rows;
    return TermBox(
      legend: legend,
      legendColor: color,
      child: rows == null
          ? Text('-- sin datos suficientes', style: mono(11, color: C.muted))
          : _fit(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: semantics,
                    excludeSemantics: true,
                    child: Text(rows.join('\n'), softWrap: false, style: mono(12, color: color, height: 1.05)),
                  ),
                  ExcludeSemantics(child: Text(axis, softWrap: false, style: mono(12, color: C.muted, height: 1.3))),
                ],
              ),
            ),
    );
  }
}

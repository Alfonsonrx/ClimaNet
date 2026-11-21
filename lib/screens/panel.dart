import 'package:flutter/material.dart';

import '../format.dart';
import '../gate.dart';
import '../layout.dart';
import '../persist.dart' show AppStyle;
import '../readings.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class PanelScreen extends StatelessWidget {
  const PanelScreen({super.key, required this.store, required this.goTo, this.gateBox});
  final ClimaStore store;
  final ValueChanged<int> goTo;
  final Widget? gateBox;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final s = store;
          final temp = s.temp;
          final hum = s.hum;
          final dist = s.dist;
          final at = s.lastMessageAt;
          final now = s.clock();
          final stats = hourStats(s.lastHour, now);
          final spark = sparkline(s.lastHour, now);
          final rx = s.log.where((l) => l.kind == LogKind.rx).toList().reversed.take(3);
          final near = dist == null ? null : distLabel(dist, s.threshold);
          return ScreenBody(
            child: TwoColumns(
              top: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    const TitleBlock(comment: 'estación meteorológica iot', title: 'PANEL_EN_VIVO'),
                    Text(
                      'rx ${at == null ? clockDash : hhmmss(at)} · msg #${thousands(s.msgCount)}',
                      style: mono(11, color: C.muted),
                    ),
                  ],
                ),
              ],
              left: [
                TermBox(
                  legend: '[01] TEMPERATURA',
                  legendColor: C.amber,
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: _fit(
                              _value(
                                temp == null ? dash : dec1(temp),
                                mono(54, weight: FontWeight.w700, letterSpacing: -2.16, color: C.amber, height: 1),
                                4,
                                '°C',
                                mono(18, weight: FontWeight.w500, color: C.muted),
                              ),
                            ),
                          ),
                          if (temp != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: C.amberDim),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Text(tempLabel(temp), style: mono(11, weight: FontWeight.w700, color: C.amber)),
                            ),
                        ],
                      ),
                      if (spark.isNotEmpty) ...[
                        FitChart(child: ExcludeSemantics(child: Text(spark, maxLines: 1, softWrap: false, style: mono(13, color: C.amber, height: 1.1)))),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final c in ['-60m', '-30m', 'ahora']) Text(c, style: mono(10, color: C.muted)),
                          ],
                        ),
                      ],
                      const SizedBox(height: 1, child: CustomPaint(painter: _Dashed())),
                      Row(
                        spacing: 14,
                        children: [
                          _stat('mín', stats == null ? dash : stats.min.toStringAsFixed(1)),
                          _stat('máx', stats == null ? dash : stats.max.toStringAsFixed(1)),
                          _stat('Δ', stats == null ? dash : deltaText(stats.delta)),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: TermBox(
                        legend: '[02] HUMEDAD',
                        legendColor: C.cyan,
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            _value(
                              hum == null ? dash : dec1(hum),
                              mono(28, weight: FontWeight.w700, letterSpacing: -0.84, height: 1),
                              2,
                              '%',
                              mono(14, color: C.muted),
                            ),
                            if (hum != null) ...[
                              _chart(humBar(hum), mono(12, color: C.cyan, height: 1.1)),
                              Text(humLabel(hum), style: mono(11, color: C.muted)),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: TermBox(
                        legend: '[03] DISTANCIA',
                        legendColor: C.purple,
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            _value(
                              dist == null ? dash : '$dist',
                              mono(28, weight: FontWeight.w700, letterSpacing: -0.84, height: 1),
                              4,
                              'cm',
                              mono(14, color: C.muted),
                            ),
                            _chart(distTrack(dist, s.threshold), mono(12, color: C.purple, height: 1.1)),
                            if (near != null)
                              Text(
                                near.text,
                                style: near.near
                                    ? mono(11, weight: FontWeight.w700, color: C.red)
                                    : mono(11, color: C.muted),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              right: [
                ?gateBox,
                TermBox(
                  legend: '[05] RX_LOG',
                  legendColor: C.muted,
                  fill: C.panel,
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 3,
                    children: [
                      for (final l in rx) _RxRow(l),
                      if (rx.isEmpty) Text('-- sin mensajes', style: mono(11, color: C.muted)),
                    ],
                  ),
                ),
                TermBox( // 007 FR-1.a, D6
                  legend: '[06] ESTILO',
                  legendColor: C.muted,
                  child: Segmented<AppStyle>(
                    options: const [(AppStyle.tech, 'TECH'), (AppStyle.original, 'ORIGINAL')],
                    selected: s.settings.style,
                    onChanged: s.setStyle,
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class GateBox extends StatelessWidget {
  const GateBox({super.key, required this.store, required this.goTo});
  final ClimaStore store;
  final ValueChanged<int> goTo;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final s = store;
          final on = s.conn == ConnState.connected;
          final open = s.gateOpen;
          final manual = s.mode == GateMode.manual;
          return TermBox(
            legend: '[04] COMPUERTA',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ExcludeSemantics(
                      child: Text(gateArt(open, small: true).join('\n'), softWrap: false, style: mono(12, color: C.green, height: 1.15)),
                    ),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(gateText(open), style: mono(18, weight: FontWeight.w700, color: open == true ? C.green : C.text)),
                          Text('${angleText(s.angle)} · ${s.mode.name}', style: mono(11, color: C.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Segmented<GateMode>(
                        options: const [(GateMode.auto, 'AUTO'), (GateMode.manual, 'MANUAL')],
                        selected: s.mode,
                        onChanged: on ? s.selectMode : null,
                      ),
                    ),
                    if (manual)
                      TermButton(
                        label: actionLabel(open),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        onPressed: on ? s.toggleGate : null,
                      ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: s.noResponse
                          ? Text(noResponseText, style: mono(11, weight: FontWeight.w700, color: C.red))
                          : Text(manual ? manualHint : autoHint(s.threshold), style: mono(11, color: C.muted)),
                    ),
                    Semantics(
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => goTo(2),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.only(left: 12),
                          alignment: Alignment.centerRight,
                          child: Text('detalle →', style: mono(11, weight: FontWeight.w700, color: C.green)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
}

Widget _value(String value, TextStyle valueStyle, double gap, String unit, TextStyle unitStyle) => Text.rich(
      TextSpan(
        text: value,
        style: valueStyle,
        children: [
          WidgetSpan(child: SizedBox(width: gap)),
          TextSpan(text: unit, style: unitStyle),
        ],
      ),
    );

Widget _fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);

Widget _chart(String text, TextStyle style) =>
    ExcludeSemantics(child: _fit(Text(text, maxLines: 1, softWrap: false, style: style)));

Widget _stat(String label, String value) => Text.rich(
      TextSpan(text: '$label ', children: [TextSpan(text: value, style: const TextStyle(color: C.text))]),
      style: mono(11, color: C.muted),
    );

class _Dashed extends CustomPainter {
  const _Dashed();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = C.border;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 4, 1), p);
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => false;
}

class _RxRow extends StatelessWidget {
  const _RxRow(this.l);
  final LogLine l;

  @override
  Widget build(BuildContext context) => Row(
        spacing: 8,
        children: [
          Text(hhmmss(l.time), style: mono(11, color: C.muted)),
          Text('←', style: mono(11, color: C.green)),
          Expanded(child: Text(l.text, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: mono(11))),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Text(
              l.value,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: mono(11, weight: FontWeight.w700, color: C.amber),
            ),
          ),
        ],
      );
}

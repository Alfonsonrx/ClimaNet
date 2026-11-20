import 'package:flutter/material.dart';

import '../format.dart';
import '../gate.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class CompuertaScreen extends StatefulWidget {
  const CompuertaScreen({super.key, required this.store});
  final ClimaStore store;

  @override
  State<CompuertaScreen> createState() => _CompuertaScreenState();
}

class _CompuertaScreenState extends State<CompuertaScreen> {
  double? drag; // slider value while dragging; published on release (plan D2)

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final s = widget.store;
          final on = s.conn == ConnState.connected;
          final open = s.gateOpen;
          final thr = drag?.round() ?? s.threshold;
          final manual = s.mode == GateMode.manual;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                const TitleBlock(comment: 'servomotor controlado por distancia', title: 'COMPUERTA'),
                TermBox(
                  legend: '[SERVO] estado',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        spacing: 12,
                        children: [
                          Text(
                            gateText(open),
                            style: mono(26, weight: FontWeight.w700, letterSpacing: -0.52, color: open == true ? C.green : C.text),
                          ),
                          Flexible(
                            child: Text.rich(
                              TextSpan(children: [
                                const TextSpan(text: 'ang='),
                                TextSpan(text: angleText(s.angle), style: const TextStyle(color: C.text)),
                                const TextSpan(text: ' dist='),
                                TextSpan(text: '${s.dist ?? dash}cm', style: const TextStyle(color: C.purple)),
                              ]),
                              style: mono(11, color: C.muted),
                            ),
                          ),
                        ],
                      ),
                      ExcludeSemantics(
                        child: DashedBox(
                          fill: C.panel,
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(gateArt(open).join('\n'), softWrap: false, style: mono(12, color: C.green, height: 1.15)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TermBox(
                  legend: '[MODO]',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      Segmented<GateMode>(
                        options: const [(GateMode.auto, 'AUTO'), (GateMode.manual, 'MANUAL')],
                        selected: s.mode,
                        onChanged: on ? s.selectMode : null,
                      ),
                      if (manual)
                        TermButton(label: actionLabel(open, long: true), onPressed: on ? s.toggleGate : null)
                      else
                        SizedBox(
                          height: 44,
                          child: DashedBox(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(autoHint(s.threshold, long: true), style: mono(11, color: C.muted)),
                            ),
                          ),
                        ),
                      if (s.noResponse) Text(noResponseText, style: mono(11, weight: FontWeight.w700, color: C.red)),
                    ],
                  ),
                ),
                TermBox(
                  legend: '[UMBRAL]',
                  legendColor: C.purple,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('distancia de apertura', style: mono(12, color: C.muted)),
                          Text('${thr}cm', style: mono(20, weight: FontWeight.w700, color: C.purple)),
                        ],
                      ),
                      Row(
                        children: [
                          TermButton(label: '[-]', color: C.border2, padding: EdgeInsets.zero, onPressed: on ? () => s.nudgeThreshold(-1) : null),
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  ExcludeSemantics(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(umbralScale(thr), style: mono(12, color: C.purple)),
                                    ),
                                  ),
                                  SliderTheme(
                                    data: const SliderThemeData(
                                      trackHeight: 44,
                                      activeTrackColor: Colors.transparent,
                                      inactiveTrackColor: Colors.transparent,
                                      disabledActiveTrackColor: Colors.transparent,
                                      disabledInactiveTrackColor: Colors.transparent,
                                      thumbColor: Colors.transparent,
                                      disabledThumbColor: Colors.transparent,
                                      overlayColor: Colors.transparent,
                                      activeTickMarkColor: Colors.transparent,
                                      inactiveTickMarkColor: Colors.transparent,
                                      disabledActiveTickMarkColor: Colors.transparent,
                                      disabledInactiveTickMarkColor: Colors.transparent,
                                      valueIndicatorColor: Colors.transparent,
                                      showValueIndicator: ShowValueIndicator.never,
                                    ),
                                    child: Slider(
                                      min: 5,
                                      max: 60,
                                      divisions: 55,
                                      value: thr.toDouble(),
                                      semanticFormatterCallback: (v) => '${v.round()} cm',
                                      onChanged: on ? (v) => setState(() => drag = v) : null,
                                      onChangeEnd: (v) {
                                        s.setThreshold(v.round());
                                        setState(() => drag = null);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          TermButton(label: '[+]', color: C.border2, padding: EdgeInsets.zero, onPressed: on ? () => s.nudgeThreshold(1) : null),
                        ],
                      ),
                      Text('→ pub ${s.topicSet.full(TopicKey.umbral)} (retenido)', style: mono(10, color: C.muted)),
                    ],
                  ),
                ),
                TermBox(
                  legend: '[EVENTOS]',
                  legendColor: C.muted,
                  fill: C.panel,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 4,
                    children: [
                      for (final e in s.events.take(4)) _EventRow(e),
                      if (s.events.isEmpty) Text('-- sin eventos', style: mono(11, color: C.muted)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _EventRow extends StatelessWidget {
  const _EventRow(this.e);
  final GateEvent e;

  @override
  Widget build(BuildContext context) => Row(
        spacing: 8,
        children: [
          Text(e.time, style: mono(11, color: C.muted)),
          Text(e.action.padRight(6), style: mono(11, weight: FontWeight.w700, color: e.open ? C.green : C.amber)),
          Text(e.src.padRight(6), style: mono(11)),
          Expanded(
            child: Text(e.detail, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: mono(11, color: C.muted)),
          ),
        ],
      );
}

/// A box with a 1 px dashed `C.border` outline.
class DashedBox extends StatelessWidget {
  const DashedBox({super.key, this.fill, this.padding = EdgeInsets.zero, required this.child});
  final Color? fill;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashedRect(fill),
        child: Padding(padding: padding, child: child),
      );
}

class _DashedRect extends CustomPainter {
  const _DashedRect(this.fill);
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (fill != null) canvas.drawRect(Offset.zero & size, Paint()..color = fill!);
    final p = Paint()..color = C.border;
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 3, 1), p);
      canvas.drawRect(Rect.fromLTWH(x, size.height - 1, 3, 1), p);
    }
    for (var y = 0.0; y < size.height; y += 6) {
      canvas.drawRect(Rect.fromLTWH(0, y, 1, 3), p);
      canvas.drawRect(Rect.fromLTWH(size.width - 1, y, 1, 3), p);
    }
  }

  @override
  bool shouldRepaint(_DashedRect old) => old.fill != fill;
}

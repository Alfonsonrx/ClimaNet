import 'package:flutter/material.dart';

import '../layout.dart';
import '../store.dart';
import 'theme.dart';
import 'widgets.dart';

/// Tab 2 in the Original style (007 FR-2.d, 004 plan §3 at the tag).
class CompuertaScreen extends StatefulWidget {
  const CompuertaScreen({super.key, required this.store});
  final ClimaStore store;

  @override
  State<CompuertaScreen> createState() => _CompuertaScreenState();
}

class _CompuertaScreenState extends State<CompuertaScreen> {
  double? drag; // the slider while held; published on release (004 FR-4.b)

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final s = widget.store;
          final on = s.conn == ConnState.connected;
          final open = s.gateOpen;
          final manual = s.mode == GateMode.manual;
          final thr = drag?.round() ?? s.threshold;
          final objeto = 'Objeto a ${s.dist ?? oDash} cm';
          return ScreenBody(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12), // 010 D4
            child: TwoColumns( // 010 FR-3.d
              spacing: 12,
              top: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                  Text('Compuerta', style: grotesk(26, letterSpacing: -0.52, color: O.ink)),
                  Text('Servomotor controlado por distancia', style: inter(13, color: O.muted)),
                ]),
              ],
              left: [
                AppCard(
                  radius: 22,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Estado actual', style: inter(12, color: O.muted)),
                          Text(oGateText(open), style: grotesk(28, color: open == true ? O.primary : O.ink)),
                        ]),
                      ),
                      Flexible(
                        child: Wrap(alignment: WrapAlignment.end, spacing: 6, runSpacing: 6, children: [
                          _Chip(oAngleText(s.angle), O.neutralSoft, O.chipInk),
                          _Chip(objeto, O.purpleSoft, O.purpleChip),
                        ]),
                      ),
                    ]),
                    GateArm(open: open == true, object: s.dist != null && s.dist! < s.threshold),
                    if (s.noResponse)
                      Text('! sin respuesta', style: inter(12, weight: FontWeight.w600, color: O.orange)),
                  ]),
                ),
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
                    PillSegmented<GateMode>(
                      options: const [(GateMode.auto, 'Automático'), (GateMode.manual, 'Manual')],
                      selected: s.mode,
                      onChanged: on ? s.selectMode : null,
                    ),
                    if (manual)
                      FilledButton(
                        onPressed: on ? s.toggleGate : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                          backgroundColor: O.action,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: O.action.withValues(alpha: .5),
                          disabledForegroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: inter(14, weight: FontWeight.w600),
                        ),
                        child: Text(open == true ? 'Cerrar compuerta' : 'Abrir compuerta'),
                      )
                    else
                      Container(
                        constraints: const BoxConstraints(minHeight: 46),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(color: O.bg, borderRadius: BorderRadius.circular(12)),
                        child: Text('Compuerta se abre automáticamente a menos de ${s.threshold} cm.',
                            style: inter(13, color: O.muted2)),
                      ),
                  ]),
                ),
              ],
              right: [
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Expanded(child: Text('Distancia de apertura', style: inter(14, weight: FontWeight.w600, color: O.ink))),
                      Text('$thr cm', style: grotesk(20, color: O.primary)),
                    ]),
                    Slider(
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
                    Text('5 cm · Se publica en ${s.topicSet.full(TopicKey.umbral)} · 60 cm',
                        textAlign: TextAlign.center, style: inter(11, color: O.muted)),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text('Actividad reciente', style: inter(14, weight: FontWeight.w600, color: O.ink)),
                ),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(children: [
                    if (s.events.isEmpty)
                      SizedBox(
                        height: 52,
                        child: Center(child: Text('Sin actividad reciente', style: inter(13, color: O.muted))),
                      ),
                    for (final (i, e) in s.events.take(3).indexed) ...[
                      if (i > 0) const Divider(height: 1, thickness: 1, color: O.divider),
                      _EventRow(e, setTopic: s.topicSet.full(TopicKey.set)),
                    ],
                  ]),
                ),
              ],
              bottom: const [Credit()],
            ),
          );
        },
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.bg, this.fg);
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: inter(12, weight: FontWeight.w600, color: fg)),
      );
}

/// 004 FR-5.a–c at the tag, read from the shared event: time `HH:MM:SS` → `HH:MM`, detail
/// `dist=Ncm` → "Objeto a N cm" (parsed here so the shared store stays as it is).
class _EventRow extends StatelessWidget {
  const _EventRow(this.e, {required this.setTopic});
  final GateEvent e;
  final String setTopic;

  @override
  Widget build(BuildContext context) {
    final auto = e.src == GateMode.auto.name;
    final title = '${e.open ? 'Abierta' : 'Cerrada'} ${auto ? 'automáticamente' : 'manualmente'}';
    final dist = RegExp(r'dist=(\d+)cm').firstMatch(e.detail)?[1] ?? oDash;
    final detail = !auto ? 'Comando enviado a $setTopic' : (e.open ? 'Objeto a $dist cm' : 'Sin obstáculos cerca');
    return SizedBox(
      height: 52,
      child: Row(spacing: 12, children: [
        Container(
          key: const ValueKey('event-dot'),
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: e.open ? O.okDot : O.offDot, shape: BoxShape.circle),
        ),
        Expanded(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: inter(14, weight: FontWeight.w600, color: O.ink)),
            Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: inter(12, color: O.muted)),
          ]),
        ),
        Text(e.time.substring(0, 5), style: inter(12, color: O.muted)),
      ]),
    );
  }
}

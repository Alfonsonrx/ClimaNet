import 'package:flutter/material.dart';

import '../format.dart';
import '../layout.dart';
import '../persist.dart' show AppStyle;
import '../readings.dart';
import '../store.dart';
import '../widgets.dart' show ClickDetector;
import 'theme.dart';
import 'widgets.dart';

// 003 FR-3.b, FR-4.c, FR-5.d at the tag.
String _tempLabel(double t) => t < 18 ? 'Fresco' : (t <= 26 ? 'Agradable' : 'Caluroso');

String _humLabel(double h) => h < 40 ? 'Ambiente seco' : (h <= 70 ? 'Humedad normal' : 'Ambiente húmedo');

String _distLabel(int d, int threshold) => d < threshold ? 'Objeto detectado' : 'Sin objetos cerca';

/// Tab 0 in the Original style (007 FR-2.c, 003 plan §3 at the tag).
class PanelScreen extends StatelessWidget {
  const PanelScreen({super.key, required this.store, required this.goTo});
  final ClimaStore store;
  final ValueChanged<int> goTo;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final s = store;
          final on = s.conn == ConnState.connected;
          final at = s.lastMessageAt;
          final now = s.clock();
          final stats = hourStats(s.lastHour, now);
          return ScreenBody(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12), // 010 D4
            child: TwoColumns( // 010 FR-3.b
              spacing: 12,
              top: [
                Row(spacing: 12, children: [
                  const IconTile(icon: Icon(Icons.thermostat), bg: O.primary, fg: O.lime, size: 42, radius: 13),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('ClimaNet', style: grotesk(21, weight: FontWeight.w700, color: O.ink)),
                      Text('Estación · Sede Arica', style: inter(12, color: O.muted)),
                    ]),
                  ),
                  StatusPill(
                    dotColor: on ? O.okDot : O.offDot,
                    ringColor: on ? O.okSoft : O.neutralSoft,
                    label: on ? 'En línea' : 'Sin conexión',
                    onTap: () => goTo(3),
                  ),
                ]),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 10,
                  children: [
                    Text('Panel en vivo', style: grotesk(26, letterSpacing: -0.52, color: O.ink)),
                    if (at != null)
                      Flexible(child: Text('Actualizado ${hhmmss(at)}', style: inter(12, color: O.muted))),
                  ],
                ),
              ],
              left: [
                _TempHero(temp: s.temp, stats: stats, points: sparkPoints(s.lastHour, now)),
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
                    Expanded(child: _HumCard(hum: s.hum)),
                    Expanded(child: _DistCard(dist: s.dist, threshold: s.threshold)),
                  ]),
                ),
              ],
              right: [
                _GateCard(store: s, goTo: goTo),
                AppCard( // 007 FR-1.a, D6
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
                    Text('Estilo', style: inter(14, weight: FontWeight.w600, color: O.ink)),
                    PillSegmented<AppStyle>(
                      options: const [(AppStyle.tech, 'Tech'), (AppStyle.original, 'Original')],
                      selected: s.settings.style,
                      onChanged: s.setStyle,
                    ),
                  ]),
                ),
              ],
            ),
          );
        },
      );
}

class _TempHero extends StatelessWidget {
  const _TempHero({required this.temp, required this.stats, required this.points});
  final double? temp;
  final ({double min, double max, double delta})? stats;
  final List<Offset> points;

  @override
  Widget build(BuildContext context) {
    final t = temp;
    final st = stats;
    Widget stat(String label, double? v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: inter(12, color: O.onHero3)),
          Text(v == null ? oDash : '${oDec1(v)}°', style: inter(17, weight: FontWeight.w600, color: Colors.white)),
        ]);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(color: O.primary, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
        Row(children: [
          const Icon(Icons.thermostat, size: 18, color: O.onHero1),
          const SizedBox(width: 6),
          Expanded(child: Text('Temperatura', style: inter(14, weight: FontWeight.w600, color: O.onHero1))),
          if (t != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
              child: Text(_tempLabel(t), style: inter(12, weight: FontWeight.w600, color: Colors.white)),
            ),
        ]),
        Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 12, children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Text(oDec1(t), style: grotesk(64, letterSpacing: -1.28, color: Colors.white)),
                Text('°C', style: grotesk(26, weight: FontWeight.w500, color: O.onHero2)),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(spacing: 16, children: [stat('Mín', st?.min), stat('Máx', st?.max)]),
          ),
        ]),
        Sparkline(points: points, label: 'Temperatura de los últimos 60 minutos'),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Hace 60 min', style: inter(11, color: O.onHero2)),
          Text('Ahora', style: inter(11, color: O.onHero2)),
        ]),
      ]),
    );
  }
}

class _HumCard extends StatelessWidget {
  const _HumCard({required this.hum});
  final double? hum;

  @override
  Widget build(BuildContext context) {
    final h = hum;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
        Row(spacing: 6, children: [
          const Icon(Icons.water_drop_outlined, size: 18, color: O.blue),
          Flexible(child: Text('Humedad', overflow: TextOverflow.ellipsis, style: inter(13, weight: FontWeight.w600, color: O.blue))),
        ]),
        Row(children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Text(oDec1(h), style: grotesk(30, color: O.ink)),
                Text('%', style: inter(15, color: O.muted)),
              ]),
            ),
          ),
          SizedBox.square(
            dimension: 40,
            child: Semantics(
              label: 'Humedad ${oDec1(h)} %',
              child: CircularProgressIndicator(
                value: ((h ?? 0) / 100).clamp(0.0, 1.0),
                strokeWidth: 5,
                color: O.blue,
                backgroundColor: O.blueSoft,
                strokeCap: StrokeCap.round,
              ),
            ),
          ),
        ]),
        Text(h == null ? '' : _humLabel(h), style: inter(12, color: O.muted)),
      ]),
    );
  }
}

class _DistCard extends StatelessWidget {
  const _DistCard({required this.dist, required this.threshold});
  final int? dist;
  final int threshold;

  @override
  Widget build(BuildContext context) {
    final d = dist;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
        Row(spacing: 6, children: [
          const Icon(Icons.sensors, size: 18, color: O.purple),
          Flexible(child: Text('Distancia', overflow: TextOverflow.ellipsis, style: inter(13, weight: FontWeight.w600, color: O.purple))),
        ]),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text(d == null ? oDash : '$d', style: grotesk(30, color: O.ink)),
            Text('cm', style: inter(15, color: O.muted)),
          ]),
        ),
        Semantics(
          label: 'Distancia ${d ?? oDash} cm, apertura a $threshold cm',
          child: SizedBox(
            key: const ValueKey('dist-track'),
            height: 16,
            child: LayoutBuilder(
              builder: (context, c) => Stack(alignment: Alignment.centerLeft, children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(color: O.purpleSoft, borderRadius: BorderRadius.circular(4)),
                ),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 600),
                  widthFactor: ((d ?? 0) / 100).clamp(0.0, 1.0),
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(color: O.purple, borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                Positioned(
                  left: c.maxWidth * (threshold / 100).clamp(0.0, 1.0) - 1,
                  child: Container(
                    key: const ValueKey('dist-marker'),
                    width: 2,
                    height: 16,
                    decoration: BoxDecoration(color: O.ink, borderRadius: BorderRadius.circular(1)),
                  ),
                ),
              ]),
            ),
          ),
        ),
        Text(d == null ? '' : _distLabel(d, threshold), style: inter(12, color: O.muted)),
      ]),
    );
  }
}

/// 004 FR-7.a–b and the Panel half of FR-2.a, d–h at the tag; "! sin respuesta" (004 FR-3.c) is shared.
class _GateCard extends StatelessWidget {
  const _GateCard({required this.store, required this.goTo});
  final ClimaStore store;
  final ValueChanged<int> goTo;

  @override
  Widget build(BuildContext context) {
    final s = store;
    final on = s.conn == ConnState.connected;
    final open = s.gateOpen;
    final manual = s.mode == GateMode.manual;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
        Row(spacing: 12, children: [
          const IconTile(icon: GateIcon(), bg: O.iconSoft, fg: O.primary),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Compuerta', style: inter(15, weight: FontWeight.w600, color: O.ink)),
              Text('Servomotor · ${oAngleText(s.angle)}', style: inter(12, color: O.muted)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: open == true ? O.okSoft : O.neutralSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(oGateText(open),
                style: inter(13, weight: FontWeight.w600, color: open == true ? O.primary : O.chipInk)),
          ),
        ]),
        Row(spacing: 10, children: [
          Expanded(
            child: PillSegmented<GateMode>(
              options: const [(GateMode.auto, 'Automático'), (GateMode.manual, 'Manual')],
              selected: s.mode,
              onChanged: on ? s.selectMode : null,
            ),
          ),
          if (manual)
            FilledButton(
              onPressed: on ? s.toggleGate : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size(88, 44),
                backgroundColor: O.action,
                foregroundColor: Colors.white,
                disabledBackgroundColor: O.action.withValues(alpha: .5),
                disabledForegroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: inter(14, weight: FontWeight.w600),
              ),
              child: Text(open == true ? 'Cerrar' : 'Abrir'),
            ),
        ]),
        Row(children: [
          Expanded(
            child: s.noResponse
                ? Text('! sin respuesta', style: inter(12, weight: FontWeight.w600, color: O.orange))
                : Text(
                    manual ? 'Control manual desde la app.' : 'Se abre sola con un objeto a menos de ${s.threshold} cm.',
                    style: inter(12, color: O.muted),
                  ),
          ),
          Semantics(
            button: true,
            label: 'Detalle',
            excludeSemantics: true,
            child: ClickDetector( // 010 FR-5.a
              onTap: () => goTo(2),
              child: Container(
                height: 44,
                constraints: const BoxConstraints(minWidth: 44),
                padding: const EdgeInsets.only(left: 12),
                alignment: Alignment.centerRight,
                child: Text('Detalle', style: inter(13, weight: FontWeight.w600, color: O.primary)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}

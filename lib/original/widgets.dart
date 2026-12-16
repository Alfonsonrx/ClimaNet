import 'package:flutter/material.dart';
import '../layout.dart';
import 'theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.radius = 20,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    required this.child,
  });
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: O.border),
        ),
        child: child,
      );
}

class PillSegmented<T> extends StatelessWidget {
  const PillSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.trackColor = O.track,
    this.trackRadius = 12,
    this.segmentRadius = 9,
  });
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T>? onChanged;
  final Color trackColor;
  final double trackRadius;
  final double segmentRadius;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(color: trackColor, borderRadius: BorderRadius.circular(trackRadius)),
      child: Row(
        children: [
          for (final (value, text) in options)
            Expanded(
              // The 36 px pill sits inside a 44 px hit area (the track's 4 px padding is hittable).
              child: MouseRegion( // 010 FR-5.a: the pointing hand only while it can be tapped
                cursor: onChanged == null ? MouseCursor.defer : SystemMouseCursors.click,
                child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onChanged == null
                    ? null
                    : () {
                        if (value != selected) onChanged(value);
                      },
                child: Semantics(
                  button: true,
                  selected: value == selected,
                  enabled: onChanged != null,
                  label: text,
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: value == selected
                          ? BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(segmentRadius),
                              boxShadow: const [O.shadow],
                            )
                          : null,
                      child: Opacity(
                        opacity: onChanged == null ? .5 : 1,
                        child: Text(
                          text,
                          style: value == selected
                              ? inter(13, weight: FontWeight.w600, color: O.primary)
                              : inter(13, weight: FontWeight.w500, color: O.muted2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ),
            ),
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.dotColor,
    required this.ringColor,
    required this.label,
    this.onTap,
  });
  final Color dotColor;
  final Color ringColor;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MouseRegion( // 010 FR-5.a
        cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // 44 px hit area around the 40 px visual pill.
        child: Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: SizedBox(
            height: 44,
            child: Center(
              widthFactor: 1,
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: O.border2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: ringColor, spreadRadius: 3)],
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(label, style: inter(13, weight: FontWeight.w600, color: O.primary)),
                  ],
                ),
              ),
            ),
          ),
        ),
        ),
      );
}

class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.bg,
    required this.fg,
    this.size = 40,
    this.radius = 12,
  });
  final Widget icon;
  final Color bg;
  final Color fg;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
        child: IconTheme(data: IconThemeData(color: fg, size: 22), child: icon),
      );
}

class GateIcon extends StatelessWidget {
  const GateIcon({super.key, this.color, this.size = 24});
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _GatePainter(color ?? IconTheme.of(context).color!),
      );
}

class _GatePainter extends CustomPainter {
  const _GatePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final path = Path()
      ..moveTo(4, 21)
      ..lineTo(4, 11)
      ..addOval(Rect.fromCircle(center: const Offset(4, 9), radius: 2))
      ..moveTo(6, 9)
      ..lineTo(21, 9);
    for (final x in const <double>[10, 14, 18]) {
      path
        ..moveTo(x, 9)
        ..lineTo(x, 12);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_GatePainter old) => old.color != color;
}

/// 003 FR-3.d at the tag: the last 60 minutes as points in 0–1 (x by time, y down by value);
/// empty below 2 readings (003 FR-3.e).
List<Offset> sparkPoints(List<(DateTime, double)> samples, DateTime now) {
  final h = [
    for (final s in samples)
      if (!now.isBefore(s.$1) && now.difference(s.$1) < const Duration(minutes: 60)) s,
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  if (h.length < 2) return const [];
  final vals = h.map((s) => s.$2);
  final lo = vals.reduce((a, b) => a < b ? a : b);
  final hi = vals.reduce((a, b) => a > b ? a : b);
  final span = hi - lo < 0.4 ? 0.4 : hi - lo;
  return [
    for (final (t, v) in h)
      Offset(1 - now.difference(t).inMilliseconds / const Duration(minutes: 60).inMilliseconds, 1 - (v - lo) / span),
  ];
}

class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.points, this.height = 64, this.color = O.lime, this.label = ''});
  final List<Offset> points;
  final double height;
  final Color color;
  final String label;

  /// Its width on the 390 px artboard (010 FR-4.b).
  static const reference = 314.0;

  @override
  Widget build(BuildContext context) {
    Widget sized(double h) => Semantics(
          label: label,
          child: SizedBox(height: h, width: double.infinity, child: CustomPaint(painter: _SparkPainter(points, color))),
        );
    if (sizeClass(context) == SizeClass.compact) return sized(height); // 010 FR-4.a
    return LayoutBuilder(builder: (context, c) => sized(height * growFactor(c.maxWidth, reference))); // FR-4.b
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.points, this.color);
  final List<Offset> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    const pad = 5.0; // room for the dot
    final pts = [for (final p in points) Offset(p.dx * (size.width - pad), pad + p.dy * (size.height - 2 * pad))];
    final line = Path()..addPolygon(pts, false);
    final fill = Path.from(line)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: .18));
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    canvas.drawCircle(pts.last, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.points != points || old.color != color;
}

/// 004 FR-6.c–d at the tag: the barrier, arm raised 72° while open, 700 ms with a slight overshoot.
class GateArm extends StatelessWidget {
  const GateArm({super.key, required this.open, this.object = false});
  final bool open;
  final bool object;

  /// From medium up the scene stops here and centres, so the object stays within the arm's reach (010 D5).
  static const maxWidth = 360.0;

  @override
  Widget build(BuildContext context) {
    final scene = _scene();
    if (sizeClass(context) == SizeClass.compact) return scene;
    return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: maxWidth), child: scene)); // FR-4.c
  }

  Widget _scene() => Semantics(
        label: open ? 'Barrera levantada' : 'Barrera baja',
        child: Container(
          height: 116,
          decoration: BoxDecoration(color: O.bg, borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Stack(children: [
            Positioned(left: 0, right: 0, bottom: 0, child: Container(height: 20, color: O.border)),
            Positioned(left: 30, bottom: 20, child: Container(width: 20, height: 60, color: O.ink)),
            Positioned(
              left: 40,
              bottom: 66,
              child: AnimatedRotation(
                turns: open ? -0.2 : 0,
                duration: const Duration(milliseconds: 700),
                curve: const Cubic(0.3, 1.3, 0.5, 1),
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 232,
                  height: 14,
                  decoration: BoxDecoration(color: O.action, borderRadius: BorderRadius.circular(7)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    for (var i = 0; i < 3; i++) Container(width: 18, height: 14, color: O.okSoft),
                  ]),
                ),
              ),
            ),
            Positioned(
              left: 31,
              bottom: 64,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(color: O.lime, shape: BoxShape.circle, border: Border.all(color: O.ink, width: 4)),
              ),
            ),
            if (object)
              Positioned(right: 30, bottom: 20, child: Container(width: 34, height: 34, color: O.purpleBlock)),
          ]),
        ),
      );
}

/// 005 FR-2.c, FR-2.e at the tag: a painted line over the range's slots, empty slots left out and
/// joined, y axis lo = ⌊min − 0.5⌋, hi = ⌈max + 0.5⌉ and their midpoint.
class AxisChart extends StatelessWidget {
  const AxisChart({super.key, required this.values, required this.color, required this.decimals, required this.label});
  final List<double?> values;
  final Color color;
  final int decimals; // of the midpoint label
  final String label;

  (double, double) get _bounds {
    final v = values.whereType<double>();
    return (
      (v.reduce((a, b) => a < b ? a : b) - 0.5).floorToDouble(),
      (v.reduce((a, b) => a > b ? a : b) + 0.5).ceilToDouble(),
    );
  }

  List<String> get yLabels {
    final (lo, hi) = _bounds;
    return [hi.toStringAsFixed(0), ((lo + hi) / 2).toStringAsFixed(decimals), lo.toStringAsFixed(0)];
  }

  /// Points in 0–1, y down, one per known slot.
  List<Offset> get points {
    final (lo, hi) = _bounds;
    return [
      for (final (i, v) in values.indexed)
        if (v != null) Offset(i / (values.length - 1), 1 - (v - lo) / (hi - lo)),
    ];
  }

  static const height = 106.0, axis = 30.0;

  /// The plot's width on the 390 px artboard (010 FR-4.b).
  static const reference = 288.0;

  @override
  Widget build(BuildContext context) {
    if (sizeClass(context) == SizeClass.compact) return _sized(height); // 010 FR-4.a
    return LayoutBuilder(builder: (context, c) => _sized(height * growFactor(c.maxWidth - axis, reference))); // FR-4.b
  }

  Widget _sized(double h) => SizedBox(
        height: h,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: axis,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final l in yLabels) Text(l, style: inter(11, color: O.muted))],
            ),
          ),
          Expanded(
            child: Semantics(
              label: label,
              child: CustomPaint(painter: _AxisPainter(points, color)),
            ),
          ),
        ]),
      );
}

class _AxisPainter extends CustomPainter {
  const _AxisPainter(this.points, this.color);
  final List<Offset> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = O.divider;
    for (final y in [0.0, size.height / 2, size.height]) {
      canvas.drawLine(Offset(0, y.clamp(0.5, size.height - 0.5)), Offset(size.width, y.clamp(0.5, size.height - 0.5)), grid);
    }
    if (points.isEmpty) return;
    const pad = 4.0;
    final pts = [for (final p in points) Offset(p.dx * size.width, pad + p.dy * (size.height - 2 * pad))];
    if (pts.length == 1) pts.add(Offset(size.width, pts.first.dy)); // 005 D8: one slot runs to the right edge
    final line = Path()..addPolygon(pts, false);
    final fill = Path.from(line)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: .12));
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_AxisPainter old) => old.points != points || old.color != color;
}

Widget _click(Widget child) => MouseRegion(cursor: SystemMouseCursors.click, child: child);

/// 010 FR-2.b–c: the four tabs on the left from medium up, the bottom bar's icons and labels (spec D7).
class OriginalRail extends StatelessWidget {
  const OriginalRail({super.key, required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: const BoxDecoration(border: Border(right: BorderSide(color: O.border))),
        child: NavigationRail(
          selectedIndex: index,
          onDestinationSelected: onTap,
          destinations: [
            for (final (icon, label) in const [
              (Icon(Icons.dashboard_outlined), 'Panel'),
              (Icon(Icons.show_chart), 'Historial'),
              (GateIcon(size: 20), 'Compuerta'),
              (Icon(Icons.wifi), 'Conexión'),
            ])
              // The rail's ink response gives no pointing hand, so each tab sets it (010 FR-5.a).
              NavigationRailDestination(icon: _click(icon), label: _click(Text(label))),
          ],
        ),
      );
}

/// 011 FR-2, FR-3: the school and career header at the top of the Panel; [pill] is the connection pill.
/// Where room runs out the career text wraps beside a full-size wordmark and, on the phone card, the logo
/// shrinks beside a full-size pill (spec D20).
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.pill});
  final Widget pill;

  // Width and height both set: the layout doesn't wait for the decoding (011 D4).
  static Widget _mark(String file, String name, double height, double ratio) => Image.asset(
        'assets/images/$file',
        width: height * ratio,
        height: height,
        fit: BoxFit.contain,
        semanticLabel: name,
      );

  static Widget _logo(double height) =>
      _mark('santo_tomas.png', 'Santo Tomás Instituto Profesional', height, 12 / 5);

  static Widget _wordmark(double height) => _mark('climanet.png', 'ClimaNet', height, 35 / 6);

  static TextStyle _careerStyle(double size) => inter(size, weight: FontWeight.w600, color: O.primary);

  @override
  Widget build(BuildContext context) => sizeClass(context) == SizeClass.expanded ? _wide() : _card();

  Widget _card() => AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(mainAxisSize: MainAxisSize.min, spacing: 10, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, spacing: 12, children: [
            Flexible(child: _logo(40)),
            pill,
          ]),
          const Divider(height: 1, thickness: 1, color: O.divider),
          Row(spacing: 10, children: [
            _wordmark(26),
            Expanded(
              child: Text(
                'Ingeniería en Informática\nSede Arica',
                textAlign: TextAlign.right,
                style: _careerStyle(11.5).copyWith(height: 1.25),
              ),
            ),
          ]),
        ]),
      );

  // The logo keeps its size here: even the narrowest wide header (900 px) has room for it.
  Widget _wide() => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, spacing: 16, children: [
        Flexible(
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: Row(mainAxisSize: MainAxisSize.min, spacing: 24, children: [
              _logo(64),
              const SizedBox(height: 64, child: VerticalDivider(width: 1, thickness: 1, color: O.border)),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    _wordmark(38),
                    Text('Ingeniería en Informática · Sede Arica', style: _careerStyle(14)),
                  ],
                ),
              ),
            ]),
          ),
        ),
        pill,
      ]);
}

/// The developer's credit at the end of every tab.
class Credit extends StatelessWidget {
  const Credit({super.key});

  @override
  Widget build(BuildContext context) =>
      Text('Desarrollado por Damián "Nerox" Contreras Orellana', textAlign: TextAlign.center, style: inter(11, color: O.muted));
}

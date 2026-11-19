import 'package:flutter/material.dart';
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
          border: Border.all(color: C.border),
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
    this.trackColor = C.track,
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
                              boxShadow: const [C.shadow],
                            )
                          : null,
                      child: Opacity(
                        opacity: onChanged == null ? .5 : 1,
                        child: Text(
                          text,
                          style: value == selected
                              ? inter(13, weight: FontWeight.w600, color: C.primary)
                              : inter(13, weight: FontWeight.w500, color: C.muted2),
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
  Widget build(BuildContext context) => GestureDetector(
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
                  border: Border.all(color: C.border2),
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
                    Text(label, style: inter(13, weight: FontWeight.w600, color: C.primary)),
                  ],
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

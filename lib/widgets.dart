import 'dart:async';

import 'package:flutter/material.dart';
import 'theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.radius = 20,
    this.padding = const EdgeInsets.all(16),
    this.color = C.panel,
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

class TermBox extends StatelessWidget {
  const TermBox({super.key, required this.legend, this.legendColor = C.green, this.fill, this.padding = const EdgeInsets.fromLTRB(12, 16, 12, 12), required this.child});
  final String legend;
  final Color legendColor;
  final Color? fill;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          Container(
            padding: padding,
            decoration: BoxDecoration(color: fill, border: Border.all(color: C.border), borderRadius: BorderRadius.circular(2)),
            child: child,
          ),
          Positioned(
            top: -8,
            left: 10,
            child: Semantics(
              header: true,
              child: Container(
                color: C.bg,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(legend, style: mono(11, weight: FontWeight.w700, letterSpacing: 0.88, color: legendColor)),
              ),
            ),
          ),
        ],
      );
}

class _Hit extends StatefulWidget {
  const _Hit({required this.label, required this.onTap, this.selected, this.ring = C.green, required this.child});
  final String label;
  final VoidCallback? onTap;
  final bool? selected;
  final Color ring;
  final Widget child;

  @override
  State<_Hit> createState() => _HitState();
}

class _HitState extends State<_Hit> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Semantics(
          button: true,
          selected: widget.selected,
          enabled: widget.onTap != null,
          label: widget.label,
          excludeSemantics: true,
          child: FocusableActionDetector(
            enabled: widget.onTap != null,
            onShowFocusHighlight: (v) => setState(() => _focused = v),
            actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                widget.child,
                if (_focused)
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: widget.ring))),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.options, required this.selected, required this.onChanged, this.labelOf});
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T>? onChanged;
  final String Function(String label, bool selected)? labelOf;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Opacity(
      opacity: onChanged == null ? .5 : 1,
      child: Container(
        height: 44,
        foregroundDecoration: BoxDecoration(border: Border.all(color: C.border2), borderRadius: BorderRadius.circular(2)),
        child: Row(
          children: [
            for (final (i, (value, text)) in options.indexed) ...[
              if (i > 0) Container(width: 1, color: C.border2),
              Expanded(
                child: _Hit(
                  label: text,
                  selected: value == selected,
                  ring: value == selected ? C.bg : C.green,
                  onTap: onChanged == null
                      ? null
                      : () {
                          if (value != selected) onChanged(value);
                        },
                  child: Container(
                    alignment: Alignment.center,
                    color: value == selected ? C.green : null,
                    child: Text(
                      labelOf?.call(text, value == selected) ?? text,
                      style: mono(12, weight: FontWeight.w700, letterSpacing: 0.72, color: value == selected ? C.bg : C.muted),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TermButton extends StatelessWidget {
  const TermButton({super.key, required this.label, required this.onPressed, this.filled = false, this.color = C.green, this.padding = const EdgeInsets.symmetric(horizontal: 12)});
  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onPressed == null ? .5 : 1,
        child: _Hit(
          label: label,
          onTap: onPressed,
          ring: filled ? C.bg : C.green,
          child: Container(
            height: 44,
            constraints: const BoxConstraints(minWidth: 44),
            padding: padding,
            decoration: BoxDecoration(color: filled ? color : null, border: Border.all(color: color), borderRadius: BorderRadius.circular(2)),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: mono(12, weight: FontWeight.w700, letterSpacing: 0.72, color: filled ? C.bg : (color == C.border2 ? C.text : color)),
              ),
            ),
          ),
        ),
      );
}

class Blink extends StatefulWidget {
  const Blink({super.key, required this.child, this.period = const Duration(milliseconds: 500)});
  final Widget child;
  final Duration period;

  @override
  State<Blink> createState() => _BlinkState();
}

class _BlinkState extends State<Blink> {
  Timer? _timer;
  bool _on = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _on = true;
    _timer = MediaQuery.maybeDisableAnimationsOf(context) == true
        ? null
        : Timer.periodic(widget.period, (_) => setState(() => _on = !_on));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Opacity(opacity: _on ? 1 : 0, child: widget.child);
}

class TitleBlock extends StatelessWidget {
  const TitleBlock({super.key, required this.comment, required this.title});
  final String comment;
  final String title;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('// $comment', style: mono(11, color: C.muted)),
          const SizedBox(height: 2),
          Row(
            children: [
              Text(title, style: mono(22, weight: FontWeight.w700, letterSpacing: -0.22)),
              ExcludeSemantics(child: Blink(child: Text('_', style: mono(22, weight: FontWeight.w700, color: C.green)))),
            ],
          ),
        ],
      );
}

class TermNav extends StatelessWidget {
  const TermNav({super.key, required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  static const _tabs = [('[■■]', 'PANEL'), ('▂▄▆█', 'HISTORIAL'), ('═╬═', 'COMPUERTA'), ('((•))', 'CONEXIÓN')];

  @override
  Widget build(BuildContext context) => Container(
        height: 64,
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.border))),
        child: Row(
          children: [
            for (final (i, (glyph, label)) in _tabs.indexed)
              Expanded(
                child: _Hit(
                  label: label,
                  selected: i == index,
                  onTap: () => onTap(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: i == index ? C.navActive : null,
                      border: Border(top: BorderSide(color: i == index ? C.green : Colors.transparent, width: 2)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(glyph, style: mono(13, weight: i == index ? FontWeight.w700 : FontWeight.w500, color: i == index ? C.green : C.muted)),
                        const SizedBox(height: 3),
                        Text(label, style: mono(10, letterSpacing: 0.8, weight: i == index ? FontWeight.w700 : FontWeight.w500, color: i == index ? C.green : C.muted)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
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


import 'dart:async';

import 'package:flutter/material.dart';
import 'layout.dart';
import 'theme.dart';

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
  Widget build(BuildContext context) => MouseRegion(
        cursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click, // 009 FR-5.a
        child: GestureDetector(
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
  const TitleBlock({super.key, required this.comment, this.comment2, required this.title});
  final String comment;
  final String? comment2;
  final String title;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in [comment, ?comment2]) Text('// $line', style: mono(11, color: C.muted)),
          const SizedBox(height: 2),
          FittedBox( // one line, shrunk only if it doesn't fit (011 FR-4.e)
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: mono(22, weight: FontWeight.w700, letterSpacing: -0.22)),
                ExcludeSemantics(child: Blink(child: Text('_', style: mono(22, weight: FontWeight.w700, color: C.green)))),
              ],
            ),
          ),
        ],
      );
}

const _brandBox = '┌───────────────────────────┐\n'
    '│      C L I M A N E T      │\n'
    '│ Ingeniería en Informática │\n'
    '│ Sede Arica                │\n'
    '└───────────────────────────┘';

/// 011 FR-5, FR-6: the Tech Panel's header, the title block with its [rx] line and the school logo: below
/// expanded the logo at its right, from expanded the logo and the text box at its left. The logo and the
/// box keep their size; the title block gives way (011 D14).
class TechPanelHeader extends StatelessWidget {
  const TechPanelHeader({super.key, required this.rx});
  final String rx;

  @override
  Widget build(BuildContext context) {
    final wide = sizeClass(context) == SizeClass.expanded;
    final block = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        TitleBlock(
          comment: wide ? 'estación meteorológica iot' : 'Ingeniería en Informática',
          comment2: wide ? null : 'Sede Arica · estación IoT',
          title: 'PANEL_EN_VIVO',
        ),
        Text(rx, style: mono(11, color: C.muted)),
      ],
    );
    final height = wide ? 66.0 : 46.0;
    // Width and height both set: the layout doesn't wait for the decoding (011 D4).
    final logo = Image.asset(
      'assets/images/santo_tomas_tech.png',
      width: height * 12 / 5,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'Santo Tomás Instituto Profesional',
    );
    if (!wide) return Row(spacing: 12, children: [Expanded(child: block), logo]);
    return Row(
      spacing: 18,
      children: [
        logo,
        Semantics(
          container: true,
          label: 'ClimaNet, Ingeniería en Informática, Sede Arica',
          excludeSemantics: true,
          child: Text(_brandBox, softWrap: false, style: mono(12, color: C.green, height: 1.2)),
        ),
        Flexible(child: block),
      ],
    );
  }
}

/// A bare tap target with the pointing hand (009 FR-5.a), for the few that don't go through `_Hit`.
class ClickDetector extends StatelessWidget {
  const ClickDetector({super.key, required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: child),
      );
}

class TermNav extends StatelessWidget {
  const TermNav({super.key, required this.index, required this.onTap, this.axis = Axis.horizontal});
  final int index;
  final ValueChanged<int> onTap;

  /// Horizontal: the bottom bar (001 FR-2.e). Vertical: the 88 px rail of medium and expanded (009 FR-2.b–c).
  final Axis axis;

  static const _tabs = [('[■■]', 'PANEL'), ('▂▄▆█', 'HISTORIAL'), ('═╬═', 'COMPUERTA'), ('((•))', 'CONEXIÓN')];

  @override
  Widget build(BuildContext context) {
    final rail = axis == Axis.vertical;
    final items = [
      for (final (i, (glyph, label)) in _tabs.indexed)
        _Hit(
          label: label,
          selected: i == index,
          onTap: () => onTap(i),
          child: Container(
            height: rail ? 64 : null,
            decoration: BoxDecoration(
              color: i == index ? C.navActive : null,
              border: rail
                  ? Border(left: BorderSide(color: i == index ? C.green : Colors.transparent, width: 2))
                  : Border(top: BorderSide(color: i == index ? C.green : Colors.transparent, width: 2)),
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
    ];
    return rail
        ? Container(
            width: 88,
            decoration: const BoxDecoration(border: Border(right: BorderSide(color: C.border))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: items),
          )
        : Container(
            height: 64,
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.border))),
            child: Row(children: [for (final item in items) Expanded(child: item)]),
          );
  }
}

/// The developer's credit at the end of every tab.
class TechCredit extends StatelessWidget {
  const TechCredit({super.key});

  @override
  Widget build(BuildContext context) =>
      Text('// desarrollado por Damián "Nerox" Contreras Orellana', textAlign: TextAlign.center, style: mono(11, color: C.muted));
}

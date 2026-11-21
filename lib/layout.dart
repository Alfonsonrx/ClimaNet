import 'package:flutter/widgets.dart';

/// 009 FR-1.a: the class depends on the window width only, never on the platform (plan D2).
enum SizeClass { compact, medium, expanded }

SizeClass sizeClassOf(double width) => width < 600
    ? SizeClass.compact
    : width < 900
        ? SizeClass.medium
        : SizeClass.expanded;

SizeClass sizeClass(BuildContext c) => sizeClassOf(MediaQuery.sizeOf(c).width);

/// 009 FR-2.a, d, e: fluid on a phone, then readable caps.
double? maxContentWidth(SizeClass c) => switch (c) {
      SizeClass.compact => null,
      SizeClass.medium => 720,
      SizeClass.expanded => 1200,
    };

/// Every Tech screen's scroll view: it spans the whole area so the wheel works anywhere (FR-2.g);
/// the cap sits inside it (plan D3).
class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.child, this.maxWidth});
  final Widget child;

  /// From medium up, this cap instead of the class's (the topic editor stays one 720 px column, FR-3.f).
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final cls = sizeClass(context);
    final max = cls == SizeClass.compact ? null : maxWidth ?? maxContentWidth(cls);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Center(child: SizedBox(width: max ?? double.infinity, child: child)),
    );
  }
}

/// 009 FR-3: one column in today's order below expanded; from expanded, [left] and [right] side by side
/// between [top] and [bottom]. Left then right reads as the one column (plan D4).
class TwoColumns extends StatelessWidget {
  const TwoColumns({super.key, this.top = const [], required this.left, required this.right, this.bottom = const []});
  final List<Widget> top, left, right, bottom;

  @override
  Widget build(BuildContext context) {
    Widget column(List<Widget> children) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 16, children: children);
    if (sizeClass(context) != SizeClass.expanded) return column([...top, ...left, ...right, ...bottom]);
    return column([
      ...top,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [Expanded(child: column(left)), Expanded(child: column(right))],
      ),
      ...bottom,
    ]);
  }
}

/// 009 FR-4.a–b, for the history charts and the Panel sparkline: compact draws them at their size,
/// shrunk only to fit; medium and expanded grow them to the box width, at most 1.5× (spec D6).
class FitChart extends StatelessWidget {
  const FitChart({super.key, required this.child});
  final Widget child;
  static const maxScale = 1.5;

  @override
  Widget build(BuildContext context) {
    final fit = FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);
    if (sizeClass(context) == SizeClass.compact) return fit;
    // Shrunk to fit width/1.5 if it must, then the whole box scaled by 1.5 to the width:
    // scale = min(1.5, width / natural) with no measuring (plan D6).
    return LayoutBuilder(
      builder: (context, c) => FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
        child: SizedBox(width: c.maxWidth / maxScale, child: fit),
      ),
    );
  }
}

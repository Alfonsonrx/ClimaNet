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
  const ScreenBody({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final max = maxContentWidth(sizeClass(context));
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

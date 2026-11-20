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

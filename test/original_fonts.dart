import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The bundled Inter, Space Grotesk and JetBrains Mono instead of the test font (a square glyph per
/// character), so the Original rail and cards measure as on a device (010 plan §5, 009 T09).
Future<void> loadOriginalFonts() async {
  for (final (family, weights) in [
    ('Inter', ['Regular', 'Medium', 'SemiBold', 'Bold']),
    ('SpaceGrotesk', ['Medium', 'SemiBold', 'Bold']),
    ('JetBrainsMono', ['Regular', 'Medium', 'Bold']),
  ]) {
    final f = FontLoader(family);
    for (final w in weights) {
      f.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
    }
    await f.load();
  }
}

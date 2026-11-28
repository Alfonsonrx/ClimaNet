import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pictures and files ClimaNet ships as its face (012 plan §5).
Future<({int width, int height, Uint8List rgba})> decode(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  final image = (await codec.getNextFrame()).image;
  final bytes = await image.toByteData(); // raw RGBA
  return (width: image.width, height: image.height, rgba: bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('012 FR-1.a the icon master is a 1024 px opaque square', () async {
    final icon = await decode('docs/images/icon.png');
    expect((icon.width, icon.height), (1024, 1024));
    for (var i = 3; i < icon.rgba.length; i += 4) {
      if (icon.rgba[i] != 255) fail('pixel ${i ~/ 4} is not opaque');
    }
  });
}

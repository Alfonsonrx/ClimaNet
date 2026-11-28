import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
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

/// The colours of [path] scaled to 16×16, each cell the average of its pixels (the decoder's own
/// scaling skips pixels, so two sizes of one picture would differ).
Future<List<double>> thumb(String path) async {
  final p = await decode(path);
  final sum = List.filled(16 * 16 * 3, 0.0);
  final count = List.filled(16 * 16, 0);
  for (var y = 0; y < p.height; y++) {
    for (var x = 0; x < p.width; x++) {
      final cell = (y * 16 ~/ p.height) * 16 + x * 16 ~/ p.width;
      count[cell]++;
      for (var c = 0; c < 3; c++) {
        sum[cell * 3 + c] += p.rgba[(y * p.width + x) * 4 + c];
      }
    }
  }
  return [for (var i = 0; i < sum.length; i++) sum[i] / count[i ~/ 3]];
}

/// "Matches the master" (012 plan §5): at 16×16 the two differ by little on average.
Future<void> expectMatchesMaster(String path) async {
  final master = await thumb('docs/images/icon.png');
  final icon = await thumb(path);
  var diff = 0.0;
  for (var i = 0; i < master.length; i++) {
    diff += (master[i] - icon[i]).abs();
  }
  expect(diff / master.length, lessThan(12), reason: '$path does not match docs/images/icon.png');
}

/// Background gradient of the maskable icons: #55C1F5 at the top row, #D4F0FD at the bottom.
List<int> gradientAt(int row, int size) {
  const top = [0x55, 0xC1, 0xF5];
  const bottom = [0xD4, 0xF0, 0xFD];
  final t = row / (size - 1);
  return [for (var c = 0; c < 3; c++) (top[c] + (bottom[c] - top[c]) * t).round()];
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

  test('012 FR-1.c the browser icons are the ClimaNet icon at the right sizes', () async {
    final favicon = await decode('web/favicon.png');
    expect((favicon.width, favicon.height), (32, 32));
    for (final size in [192, 512]) {
      final plain = await decode('web/icons/Icon-$size.png');
      expect((plain.width, plain.height), (size, size));
    }

    for (final path in ['web/favicon.png', 'web/icons/Icon-192.png', 'web/icons/Icon-512.png']) {
      await expectMatchesMaster(path);
    }
  });

  test('012 FR-1.c the manifest lists four icons and each file exists', () {
    final manifest = jsonDecode(File('web/manifest.json').readAsStringSync()) as Map;
    final icons = manifest['icons'] as List;
    expect(icons, hasLength(4));
    for (final icon in icons) {
      final src = (icon as Map)['src'] as String;
      expect(File('web/$src').existsSync(), isTrue, reason: 'web/$src is missing');
    }
  });

  test('012 FR-1.e the maskable icons keep the station inside the safe circle', () async {
    for (final size in [192, 512]) {
      final icon = await decode('web/icons/Icon-maskable-$size.png');
      expect((icon.width, icon.height), (size, size));
      final centre = (size - 1) / 2;
      final limit = 0.4 * size;
      for (var y = 0; y < size; y++) {
        final bg = gradientAt(y, size);
        for (var x = 0; x < size; x++) {
          final dist = math.sqrt(math.pow(x - centre, 2) + math.pow(y - centre, 2));
          if (dist <= limit) continue;
          final i = (y * size + x) * 4;
          for (var c = 0; c < 3; c++) {
            if ((icon.rgba[i + c] - bg[c]).abs() > 10) {
              fail('Icon-maskable-$size.png pixel ($x,$y) outside the safe circle is not background');
            }
          }
        }
      }
    }
  });
}

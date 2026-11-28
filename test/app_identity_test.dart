import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:climanet/theme.dart';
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

  const densities = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
  const res = 'android/app/src/main/res';

  test('012 FR-1.b the Android legacy icons are the ClimaNet icon at each density', () async {
    for (final MapEntry(key: density, value: size) in densities.entries) {
      final path = '$res/mipmap-$density/ic_launcher.png';
      final icon = await decode(path);
      expect((icon.width, icon.height), (size, size), reason: path);
      await expectMatchesMaster(path);
    }
  });

  test('012 FR-1.b the Android adaptive icon names a background and a foreground that exist', () async {
    final xml = File('$res/mipmap-anydpi-v26/ic_launcher.xml').readAsStringSync();
    String named(String layer) =>
        RegExp('<$layer\\s+android:drawable="([^"]+)"').firstMatch(xml)?.group(1) ?? 'no $layer';
    expect(named('background'), '@drawable/ic_launcher_background');
    expect(File('$res/drawable/ic_launcher_background.xml').existsSync(), isTrue);
    expect(named('foreground'), '@mipmap/ic_launcher_foreground');
    for (final MapEntry(key: density, value: legacy) in densities.entries) {
      final path = '$res/mipmap-$density/ic_launcher_foreground.png';
      final picture = await decode(path);
      final size = legacy * 108 ~/ 48;
      expect((picture.width, picture.height), (size, size), reason: path);
    }
  });

  test('012 FR-1.e the Android foregrounds keep the station inside the safe circle', () async {
    for (final density in densities.keys) {
      final path = '$res/mipmap-$density/ic_launcher_foreground.png';
      final picture = await decode(path);
      final size = picture.width;
      final centre = (size - 1) / 2;
      final limit = size * 33 / 108;
      var opaque = 0;
      for (var y = 0; y < size; y++) {
        for (var x = 0; x < size; x++) {
          final alpha = picture.rgba[(y * size + x) * 4 + 3];
          if (alpha == 255) opaque++;
          if (alpha <= 16) continue;
          if (math.sqrt(math.pow(x - centre, 2) + math.pow(y - centre, 2)) > limit) {
            fail('$path pixel ($x,$y) is outside the safe circle');
          }
        }
      }
      expect(opaque / (size * size), greaterThan(0.08), reason: '$path is almost empty');
    }
  });

  String page() => File('web/index.html').readAsStringSync();

  /// The body of the first CSS rule for [selector] in the page, without spaces after ':'.
  String css(String selector) {
    final rule = RegExp('(?:^|[\\s}>])$selector\\s*\\{([^}]*)\\}').firstMatch(page())?.group(1);
    return (rule ?? '').replaceAll(RegExp(r':\s+'), ':');
  }

  String splashTag() => RegExp(r'<img\s[^>]*id="splash"[^>]*>').firstMatch(page())?.group(0) ?? '';

  test('012 FR-2.a the loading page shows the cut-out sticker centred on the dark ground', () async {
    final ground = (C.bg.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    expect(css('body').toLowerCase(), contains('background:#$ground'));
    expect(splashTag(), contains('src="splash.webp"'));
    expect(page().indexOf(splashTag()), lessThan(page().indexOf('flutter_bootstrap.js" async')));
    expect(css('#splash'), allOf(contains('position:fixed'), contains('inset:0'), contains('margin:auto')));
    expect(css('#splash'), contains('z-index:'));

    expect(File('web/splash.webp').lengthSync(), lessThanOrEqualTo(200000));
    final p = await decode('web/splash.webp');
    expect(p.width, 800);
    for (final (x, y) in [(0, 0), (p.width - 1, 0), (0, p.height - 1), (p.width - 1, p.height - 1)]) {
      expect(p.rgba[(y * p.width + x) * 4 + 3], 0, reason: 'corner ($x,$y) is not transparent');
    }
  });

  test('012 FR-2.b the loading picture fits any window at its proportions without scrolling', () {
    expect(page(), contains('<meta name="viewport" content="width=device-width, initial-scale=1">'));
    expect(css('body'), contains('margin:0'));
    expect(
      css('#splash'),
      allOf(
        contains('position:fixed'),
        contains('max-width:min(90vw, 420px)'),
        contains('max-height:90vh'),
        contains('height:auto'),
      ),
    );
  });

  test('012 FR-2.c the loading picture is named for a screen reader', () {
    expect(
      RegExp(r'\salt="([^"]*)"').firstMatch(splashTag())?.group(1),
      'ClimaNet, estación IoT. Santo Tomás Instituto Profesional, Ingeniería en Informática, Sede Arica',
    );
  });

  test('012 FR-2.d the loading screen is removed on the first frame', () {
    expect(
      page(),
      matches(RegExp(r"window\.addEventListener\(\s*'flutter-first-frame'[\s\S]{0,120}?"
          r"getElementById\('splash'\)\.remove\(\)")),
    );
  });

  /// An Android XML file without its comments; the template's ones mention light colours.
  String xml(String path) =>
      File('$res/$path').readAsStringSync().replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

  /// The parent and the items of [style] in a styles file.
  ({String parent, Map<String, String> items}) theme(String path, String style) {
    final block = RegExp('<style name="$style" parent="([^"]*)">([\\s\\S]*?)</style>').firstMatch(xml(path));
    if (block == null) fail('$path has no $style');
    return (
      parent: block.group(1)!,
      items: {
        for (final item in RegExp(r'<item name="([^"]+)">([^<]*)</item>').allMatches(block.group(2)!))
          item.group(1)!: item.group(2)!.trim(),
      },
    );
  }

  const ground = '@color/climanet_ground';
  const window = 'android:windowBackground';
  const launchBackgrounds = ['drawable/launch_background.xml', 'drawable-v21/launch_background.xml'];
  const baseStyles = ['values/styles.xml', 'values-night/styles.xml'];
  const v31Styles = ['values-v31/styles.xml', 'values-night-v31/styles.xml'];

  test('012 FR-3.a up to Android 11 the app starts on the sticker centred on the dark ground', () async {
    for (final path in launchBackgrounds) {
      expect(
        xml(path),
        matches(RegExp('<layer-list[^>]*>\\s*<item android:drawable="$ground"\\s*/>\\s*'
            r'<item>\s*<bitmap\s+android:gravity="center"\s+android:src="@drawable/splash_sticker"\s*/>'
            r'\s*</item>\s*</layer-list>')),
        reason: path,
      );
    }
    for (final path in baseStyles) {
      expect(theme(path, 'LaunchTheme').items[window], '@drawable/launch_background', reason: path);
    }
    final p = await decode('$res/drawable-xxxhdpi/splash_sticker.webp');
    expect(p.width, 1152);
    for (final (x, y) in [(0, 0), (p.width - 1, 0), (0, p.height - 1), (p.width - 1, p.height - 1)]) {
      expect(p.rgba[(y * p.width + x) * 4 + 3], 0, reason: 'corner ($x,$y) is not transparent');
    }
  });

  test('012 FR-3.b from Android 12 the system start screen has the dark ground and no sticker', () {
    for (final (i, path) in v31Styles.indexed) {
      final launch = theme(path, 'LaunchTheme');
      expect(launch.parent, theme(baseStyles[i], 'LaunchTheme').parent, reason: path);
      expect(launch.items, {'android:windowSplashScreenBackground': ground, window: ground}, reason: path);
      expect(xml(path), isNot(anyOf(contains('splash_sticker'), contains('launch_background'))), reason: path);
    }
  });

  test('012 FR-3.c light and dark mode start on the same dark ground', () {
    final hex = (C.bg.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final colour = RegExp(r'<color name="climanet_ground">([^<]*)</color>').firstMatch(xml('values/colors.xml'));
    expect(colour?.group(1)?.toLowerCase(), '#$hex');
    for (final dir in Directory(res).listSync().whereType<Directory>()) {
      final name = dir.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (!name.startsWith('values-')) continue;
      for (final file in dir.listSync().whereType<File>()) {
        expect(file.readAsStringSync(), isNot(contains('<color name="climanet_ground"')), reason: file.path);
      }
    }
    for (final path in [...baseStyles, ...v31Styles]) {
      final background = theme(path, 'LaunchTheme').items[window];
      if (background == '@drawable/launch_background') {
        for (final drawable in launchBackgrounds) {
          expect(xml(drawable), contains('android:drawable="$ground"'), reason: drawable);
        }
      } else {
        expect(background, ground, reason: path);
      }
    }
  });

  test('012 FR-3.d no light background shows before the first screen', () {
    for (final path in [...baseStyles, ...v31Styles, ...launchBackgrounds]) {
      expect(
        xml(path),
        isNot(matches(RegExp(r'colorBackground|@android:color/|background_light|white|#fff', caseSensitive: false))),
        reason: path,
      );
    }
    for (final path in baseStyles) {
      expect(theme(path, 'NormalTheme').items[window], ground, reason: path);
    }
  });

  String readme() => File('README.md').readAsStringSync().replaceAll('\r\n', '\n');

  /// The text under the "## [title]" heading, up to the next "## " one.
  String section(String title) =>
      RegExp('\n## $title\n([\\s\\S]*?)(?=\n## |\$)').firstMatch(readme())?.group(1) ?? '';

  /// The setting names the sketch needs, read from the example file (never from secrets.h).
  List<String> settings() => [
        for (final m in RegExp(r'^\s*#define\s+(\w+)', multiLine: true)
            .allMatches(File('codigo_meteorologico/secrets.h.example').readAsStringSync()))
          m.group(1)!,
      ];

  const about = 'Qué es ClimaNet';
  const features = 'Qué hace la app';
  const screens = 'Pantallas';
  const station = 'La estación: cargar el sketch';
  const run = 'Cómo ejecutar la app';

  test('012 FR-4.a the README is in Spanish, with none of the template text', () {
    expect(
      [for (final m in RegExp(r'^## (.+)$', multiLine: true).allMatches(readme())) m.group(1)],
      [about, features, screens, station, run],
    );
    expect(readme(), isNot(anyOf(contains('A new Flutter project'), contains('Getting Started'))));
  });

  test('012 FR-4.b the README opens with the centred sticker above the name, school, career and campus', () {
    final opening = RegExp(r'^<p align="center">\s*<img src="docs/images/sticker\.png"[^>]*>\s*</p>')
        .firstMatch(readme())
        ?.group(0);
    expect(opening, isNotNull, reason: 'the file does not start with the centred sticker');
    expect(opening, matches(RegExp(r'\salt="[^"]{10,}"')));
    final header = readme().substring(opening!.length).split('\n## ').first;
    expect(header, contains('<h1 align="center">ClimaNet</h1>'));
    var at = 0;
    for (final line in ['ClimaNet', 'Santo Tomás Instituto Profesional', 'Ingeniería en Informática', 'Sede Arica']) {
      at = header.indexOf(line, at);
      expect(at, isNonNegative, reason: '"$line" is missing or out of order');
    }
    expect(File('docs/images/sticker.png').existsSync(), isTrue);
  });

  test('012 FR-4.c the README describes the station and lists what the app does', () {
    expect(section(about).trim().length, greaterThan(100));
    expect(RegExp(r'^- ', multiLine: true).allMatches(section(features)).length, greaterThanOrEqualTo(5));
  });

  test('012 FR-4.d the README shows the Panel in the Tech and the Original styles', () {
    for (final path in ['docs/images/panel-tech.png', 'docs/images/panel-original.png']) {
      expect(section(screens), contains('src="$path"'));
      expect(File(path).existsSync(), isTrue, reason: '$path is missing');
    }
  });

  test('012 FR-4.e the README gives the steps to run on Android, Windows and a browser', () {
    String part(String name) =>
        RegExp('\n### $name\n([\\s\\S]*?)(?=\n###? |\$)').firstMatch(section(run))?.group(1) ?? '';
    expect(part('Android'), contains('flutter build apk'));
    expect(part('Windows'), contains('flutter run -d windows'));
    expect(part('Navegador'), contains('flutter run -d chrome'));
  });

  test('012 FR-4.f the README gives the steps to load the sketch and names every setting', () {
    final text = section(station);
    expect(text, contains('codigo_meteorologico/'));
    expect(text, contains('secrets.h.example'));
    expect(text, matches(RegExp(r'secrets\.h(?!\.example)')));
    expect(settings(), isNotEmpty);
    for (final name in settings()) {
      expect(text, matches(RegExp('\\b$name\\b')), reason: '$name is not documented');
    }
  });

  test('012 FR-4.g the README holds no e-mail address and no setting value', () {
    expect(readme(), isNot(matches(RegExp(r'[\w.+-]+@[\w-]+\.[A-Za-z]{2,}'))));
    for (final name in settings()) {
      expect(readme(), isNot(matches(RegExp('$name[`*:|\\s]*["\'=“]'))), reason: '$name has a value');
    }
  });
}

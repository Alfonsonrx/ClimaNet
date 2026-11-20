import 'package:web/web.dart' as web;

/// Named texts in the browser's per-site store (008 plan D4). A blocked store throws on access and a
/// full one on write; either way the app only forgets (FR-4.c–d).
class Blobs {
  String? read(String name) {
    try {
      return web.window.localStorage.getItem('climanet/$name');
    } catch (_) {
      return null;
    }
  }

  bool write(String name, String text) {
    try {
      web.window.localStorage.setItem('climanet/$name', text);
      return true;
    } catch (_) {
      return false;
    }
  }
}

Future<Blobs> openBlobs() async => Blobs();

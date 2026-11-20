import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Named text files in the app's own folder (Android, Windows).
class Blobs {
  Blobs(this.dir);
  final Directory dir;

  String? read(String name) {
    try {
      return File('${dir.path}/$name').readAsStringSync();
    } on FileSystemException {
      return null;
    }
  }

  /// Temp file then rename, so a kill mid-write keeps the old file (008 plan D5); false if refused.
  bool write(String name, String text) {
    try {
      File('${dir.path}/$name.tmp')
        ..writeAsStringSync(text, flush: true)
        ..renameSync('${dir.path}/$name');
      return true;
    } on FileSystemException {
      return false;
    }
  }
}

Future<Blobs> openBlobs() async {
  final dir = await getApplicationSupportDirectory();
  dir.createSync(recursive: true);
  return Blobs(dir);
}

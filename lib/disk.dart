import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'store.dart';

Future<Store> openStore() async =>
    DiskStore(await getApplicationSupportDirectory());

class DiskStore implements Store {
  DiskStore(Directory dir) : file = File('${dir.path}/yoi-album.json');
  final File file;
  @override
  Future<String?> read() async {
    if (!await file.exists()) return null;
    return file.readAsString();
  }

  @override
  Future<void> write(String value) async {
    // Flush beside the original, then atomically replace it on Android/iOS.
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(value, flush: true);
    await tmp.rename(file.path);
  }
}

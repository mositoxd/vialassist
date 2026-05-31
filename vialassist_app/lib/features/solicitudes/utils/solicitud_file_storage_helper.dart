import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class SolicitudFileStorageHelper {
  static Future<Directory> _baseDir() async {
    final dir = await getApplicationDocumentsDirectory();
    final target = Directory('${dir.path}/solicitudes_evidencias');

    if (!await target.exists()) {
      await target.create(recursive: true);
    }

    return target;
  }

  static Future<File> persistFile(
    File sourceFile, {
    required String prefix,
  }) async {
    final exists = await sourceFile.exists();
    if (!exists) {
      throw Exception(
        'El archivo seleccionado ya no existe. Vuelve a seleccionarlo.',
      );
    }

    final dir = await _baseDir();

    final originalName = p.basename(sourceFile.path);
    final ext = p.extension(originalName).isNotEmpty
        ? p.extension(originalName)
        : '.dat';

    final safeName =
        '${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext';

    final targetPath = p.join(dir.path, safeName);

    return sourceFile.copy(targetPath);
  }

  static Future<List<File>> persistMany(
    List<File> files, {
    required String prefix,
  }) async {
    final List<File> output = [];

    for (final file in files) {
      output.add(await persistFile(file, prefix: prefix));
    }

    return output;
  }

  static Future<void> safeDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
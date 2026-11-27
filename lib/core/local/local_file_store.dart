import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalFileStore {
  LocalFileStore._();

  static Future<Directory> _root() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(documents.path, 'local_files'));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  static Future<String> copyPickedFile(PlatformFile file) async {
    final sourcePath = file.path;
    if (sourcePath == null || sourcePath.isEmpty) {
      throw const FileSystemException('Selected file has no path.');
    }

    final root = await _root();
    final safeName = file.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final target = File(p.join(root.path, fileName));
    await File(sourcePath).copy(target.path);
    return target.path;
  }

  static Future<List<String>> copyPhotos(List<PlatformFile> files) async {
    final paths = <String>[];
    for (final file in files) {
      if (file.path == null || file.path!.isEmpty) continue;
      paths.add(await copyPickedFile(file));
    }
    return paths;
  }

  static Future<String?> copyIssueVoucher(PlatformFile? file) async {
    if (file == null || file.path == null || file.path!.isEmpty) return null;
    return copyPickedFile(file);
  }

  static String fileNameFromPath(String path) => p.basename(path);

  static bool isLocalPath(String path) {
    return path.startsWith('/') ||
        path.contains(':\\') ||
        path.startsWith('file:');
  }
}

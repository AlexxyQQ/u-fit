import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../../core/error/app_exception.dart';

@lazySingleton
class RestoreJournalDataSource {
  RestoreJournalDataSource({
    @ignoreParam
    Future<Directory> Function() directory = getApplicationSupportDirectory,
  }) : _directory = directory;

  static const String fileName = 'drive_restore_journal.json.gz';

  final Future<Directory> Function() _directory;

  Future<Uint8List?> read() => _files(() async {
    final file = await _file();
    return file.existsSync() ? file.readAsBytes() : null;
  });

  Future<void> write({required Uint8List bytes}) => _files(() async {
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsBytes(bytes, flush: true);
    await temporary.rename(file.path);
  });

  Future<void> delete() => _files(() async {
    final file = await _file();
    if (file.existsSync()) {
      await file.delete();
    }
  });

  Future<File> _file() async => File('${(await _directory()).path}/$fileName');

  Future<T> _files<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FileSystemException catch (error) {
      throw StorageException(debugMessage: 'restore journal', cause: error);
    }
  }
}

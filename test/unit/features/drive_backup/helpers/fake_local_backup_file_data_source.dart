import 'dart:typed_data';

import 'package:ultima_companion/features/drive_backup/data/data_sources/local/local_backup_file_data_source.dart';

class FakeLocalBackupFileDataSource implements ILocalBackupFileDataSource {
  bool cancelSave = false;
  bool cancelPick = false;
  String? savedFileName;
  String? savedMimeType;
  Uint8List? savedBytes;
  Uint8List? nextPickBytes;

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    if (cancelSave) {
      return false;
    }
    savedFileName = fileName;
    savedMimeType = mimeType;
    savedBytes = Uint8List.fromList(bytes);
    return true;
  }

  @override
  Future<Uint8List?> pick({required int maxBytes}) async {
    if (cancelPick) {
      return null;
    }
    return nextPickBytes ?? savedBytes;
  }
}

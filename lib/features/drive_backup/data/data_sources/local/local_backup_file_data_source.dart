import 'dart:typed_data';

abstract interface class ILocalBackupFileDataSource {
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  });

  Future<Uint8List?> pick({required int maxBytes});
}

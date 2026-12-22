import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';
import '../../helpers/drive_failure_mapper.dart';
import 'local_backup_file_data_source.dart';

@LazySingleton(as: ILocalBackupFileDataSource)
class LocalBackupFileDataSourceImpl implements ILocalBackupFileDataSource {
  const LocalBackupFileDataSourceImpl();

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    try {
      final saved = await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: mimeType,
      );
      return saved != null;
    } on AppException {
      rethrow;
    } on Exception catch (error) {
      throw StorageException(debugMessage: 'local backup save', cause: error);
    }
  }

  @override
  Future<Uint8List?> pick({required int maxBytes}) async {
    try {
      final file = await FilePicker.pickFile();
      if (file == null) {
        return null;
      }
      if ((await file.length() ?? 0) > maxBytes) {
        throw const ValidationException(
          statusCode: DriveFailureMapper.tooLarge,
        );
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > maxBytes) {
        throw const ValidationException(
          statusCode: DriveFailureMapper.tooLarge,
        );
      }
      return bytes;
    } on AppException {
      rethrow;
    } on Exception catch (error) {
      throw StorageException(debugMessage: 'local backup read', cause: error);
    }
  }
}

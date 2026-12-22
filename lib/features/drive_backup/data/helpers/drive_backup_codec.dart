import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../../../core/error/app_exception.dart';
import '../models/backup_contents.dart';
import 'drive_failure_mapper.dart';

abstract final class DriveBackupCodec {
  static const String fileName = 'ultima-companion-backup.json.gz';
  static const String contentType = 'application/gzip';
  static const String format = 'ultima-companion-backup';
  static const int version = 1;
  static const int maxBytes = 32 * 1024 * 1024;
  static const int maxDecodedBytes = 128 * 1024 * 1024;

  static Uint8List encode({
    required BackupContents contents,
    required DateTime createdAt,
  }) => Uint8List.fromList(
    gzip.encode(
      utf8.encode(
        jsonEncode({
          'format': format,
          'version': version,
          'createdAt': createdAt.toUtc().toIso8601String(),
          'checksum': fingerprint(contents: contents),
          'payload': _canonical(contents: contents),
        }),
      ),
    ),
  );

  static BackupContents decode({required List<int> bytes}) {
    try {
      final decoded = <int>[];
      final sink = gzip.decoder.startChunkedConversion(
        ByteConversionSink.withCallback(decoded.addAll),
      );
      for (var start = 0; start < bytes.length; start += 4096) {
        sink.add(bytes.sublist(start, (start + 4096).clamp(0, bytes.length)));
        if (decoded.length > maxDecodedBytes) {
          throw const ValidationException(
            statusCode: DriveFailureMapper.tooLarge,
          );
        }
      }
      sink.close();
      final json = jsonDecode(utf8.decode(decoded)) as Map<String, dynamic>;
      if (json['format'] != format) {
        throw const ParseException(debugMessage: 'backup format');
      }
      final found = json['version'] as int;
      if (found > version) {
        throw const ValidationException(
          statusCode: DriveFailureMapper.incompatible,
        );
      }
      final payload = json['payload'] as Map<String, dynamic>;
      if (found < 1 || _hash(value: payload) != json['checksum']) {
        throw const ParseException(debugMessage: 'backup checksum');
      }
      return BackupContents.fromJson(payload);
    } on AppException {
      rethrow;
    } on Object catch (error) {
      throw ParseException(debugMessage: 'backup encoding', cause: error);
    }
  }

  static String fingerprint({required BackupContents contents}) =>
      _hash(value: _canonical(contents: contents));

  static String _hash({required Object value}) =>
      sha256.convert(utf8.encode(jsonEncode(value))).toString();

  static Map<String, Object> _canonical({required BackupContents contents}) {
    Map<String, Object> sorted(Map<String, Object> map) => {
      for (final key in map.keys.toList()..sort()) key: map[key]!,
    };
    return {
      'preferences': sorted(contents.preferences),
      'faceSlots': sorted(contents.faceSlots),
      'records': sorted(contents.records),
    };
  }
}

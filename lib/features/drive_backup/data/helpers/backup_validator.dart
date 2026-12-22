import 'dart:convert';

import '../../../../core/error/app_exception.dart';
import '../enums/backup_value_kind.dart';
import '../models/backup_contents.dart';
import 'backup_key_policy.dart';
import 'drive_failure_mapper.dart';

abstract final class BackupValidator {
  static const int slotCount = 7;
  static const int maxFaceBytes = 8 * 1024 * 1024;

  static BackupContents sanitize({required BackupContents contents}) =>
      BackupContents(
        preferences: {
          for (final entry in contents.preferences.entries)
            if (isValidPreference(key: entry.key, value: entry.value))
              entry.key: entry.value,
        },
        faceSlots: {
          for (final entry in contents.faceSlots.entries)
            if (isValidSlot(slot: entry.key, contents: entry.value))
              entry.key: entry.value,
        },
        records: {
          for (final entry in contents.records.entries)
            if (!BackupKeyPolicy.isExcluded(key: entry.key))
              entry.key: entry.value,
        },
      );

  static void validate({required BackupContents contents}) {
    if (contents.preferences.keys.any(
          (key) => BackupKeyPolicy.kindOf(key: key) == null,
        ) ||
        contents.records.keys.any(
          (key) => BackupKeyPolicy.isExcluded(key: key),
        )) {
      throw const ValidationException(
        statusCode: DriveFailureMapper.incompatible,
      );
    }
    if (sanitize(contents: contents) != contents) {
      throw const ParseException(debugMessage: 'backup value');
    }
  }

  static bool isValidPreference({required String key, required Object value}) =>
      switch (BackupKeyPolicy.kindOf(key: key)) {
        null => false,
        BackupValueKind.flag => value is bool,
        BackupValueKind.text => value is String,
        BackupValueKind.json => value is String && _isJson(source: value),
      };

  static bool isValidSlot({required String slot, required String contents}) {
    final number = int.tryParse(slot);
    if (number == null ||
        number < 1 ||
        number > slotCount ||
        '$number' != slot ||
        contents.length > maxFaceBytes * 2) {
      return false;
    }
    try {
      final json = jsonDecode(contents) as Map<String, dynamic>;
      final bytes = base64Decode(json['bytes'] as String);
      final faceId = json['faceId'] as int;
      return json['name'] is String &&
          (json['design'] == null || json['design'] is Map<String, dynamic>) &&
          bytes.isNotEmpty &&
          bytes.length <= maxFaceBytes &&
          faceId > 0 &&
          faceId <= 0x7fffffff;
    } on FormatException {
      return false;
    } on TypeError {
      return false;
    }
  }

  static bool _isJson({required String source}) {
    try {
      jsonDecode(source);
      return true;
    } on FormatException {
      return false;
    }
  }
}

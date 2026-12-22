import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';
import '../../../../health/domain/entities/health_day.dart';
import '../../helpers/health_day_payload_encoder.dart';

typedef SaveCsvFile =
    Future<String?> Function({
      required String fileName,
      required Uint8List bytes,
    });

@lazySingleton
class HealthCsvExporter {
  HealthCsvExporter({@ignoreParam SaveCsvFile? saveFile})
    : _saveFile = saveFile ?? _defaultSaveFile;

  static const String header =
      'date,steps,distance_meters,calories,sleep_minutes,deep_minutes,'
      'light_minutes,rem_minutes,awake_minutes,heart_low,heart_average,'
      'heart_high,stress_average,oxygen,systolic,diastolic';

  final SaveCsvFile _saveFile;

  String encode({required List<HealthDay> days}) {
    final buffer = StringBuffer(header)..writeln();
    for (final day in days) {
      final values = [
        HealthDayPayloadEncoder.dayKey(date: day.date),
        _cell(value: day.steps),
        _cell(value: day.distanceMeters),
        _cell(value: day.calories),
        _cell(value: day.sleepMinutes > 0 ? day.sleepMinutes : null),
        _cell(value: day.deepMinutes),
        _cell(value: day.lightMinutes),
        _cell(value: day.remMinutes),
        _cell(value: day.awakeMinutes),
        _cell(value: day.heartLow),
        _cell(value: day.heartAverage),
        _cell(value: day.heartHigh),
        _cell(value: day.stressAverage),
        _cell(value: day.oxygen),
        _cell(value: day.systolic),
        _cell(value: day.diastolic),
      ];
      buffer.writeln(values.join(','));
    }
    return buffer.toString();
  }

  Future<String?> export({required List<HealthDay> days, DateTime? now}) async {
    if (days.isEmpty) {
      throw const CacheMissException(debugMessage: 'health_export_empty');
    }
    final csv = encode(days: days);
    final stamp = HealthDayPayloadEncoder.dayKey(date: now ?? DateTime.now());
    try {
      return await _saveFile(
        fileName: 'u-fit-health-$stamp.csv',
        bytes: Uint8List.fromList(utf8.encode(csv)),
      );
    } on AppException {
      rethrow;
    } on Object catch (error) {
      throw StorageException(debugMessage: 'csv_export_failed', cause: error);
    }
  }

  String _cell({required int? value}) => value == null ? '' : '$value';

  static Future<String?> _defaultSaveFile({
    required String fileName,
    required Uint8List bytes,
  }) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'text/csv',
    );
    return uri?.toString();
  }
}

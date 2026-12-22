import 'package:injectable/injectable.dart';

import '../../../../../core/services/watch_link/domain/enums/watch_characteristic.dart';
import '../../../../../core/services/watch_link/domain/watch_transport.dart';

@lazySingleton
class WorkoutSensorDataSource {
  const WorkoutSensorDataSource({required IWatchTransport transport})
    : _transport = transport;

  final IWatchTransport _transport;

  Stream<int> heartRates() => _transport.incoming
      .where((value) => value.characteristic == WatchCharacteristic.heartRate)
      .map((value) => parseHeartRate(bytes: value.bytes))
      .where((bpm) => bpm != null && bpm > 0)
      .cast<int>();

  Stream<int> stepTotals() => _transport.incoming
      .where((value) => value.characteristic == WatchCharacteristic.steps)
      .map((value) => parseSteps(bytes: value.bytes))
      .where((total) => total != null)
      .cast<int>();

  static int? parseHeartRate({required List<int> bytes}) {
    if (bytes.length < 2) {
      return null;
    }
    final isWide = bytes[0] & 1 == 1;
    if (isWide) {
      return bytes.length < 3 ? null : bytes[1] | (bytes[2] << 8);
    }
    return bytes[1];
  }

  static int? parseSteps({required List<int> bytes}) {
    if (bytes.length < 3) {
      return null;
    }
    return bytes[0] | (bytes[1] << 8) | (bytes[2] << 16);
  }
}

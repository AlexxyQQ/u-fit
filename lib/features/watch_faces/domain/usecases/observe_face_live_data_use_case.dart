import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../health/domain/entities/health_day.dart';
import '../../../health/domain/usecases/get_health_history_use_case.dart';
import '../../../health/domain/usecases/observe_health_history_use_case.dart';
import '../../../watch_connection/domain/usecases/observe_watch_session_use_case.dart';
import '../entities/face_live_data.dart';

@lazySingleton
class ObserveFaceLiveDataUseCase {
  const ObserveFaceLiveDataUseCase({
    required GetHealthHistoryUseCase getHistory,
    required ObserveHealthHistoryUseCase observeHistory,
    required ObserveWatchSessionUseCase observeSession,
  }) : _getHistory = getHistory,
       _observeHistory = observeHistory,
       _observeSession = observeSession;

  static const Duration tick = Duration(seconds: 1);

  final GetHealthHistoryUseCase _getHistory;
  final ObserveHealthHistoryUseCase _observeHistory;
  final ObserveWatchSessionUseCase _observeSession;

  /// Steps, distance and calories come from today's synced record; heart rate
  /// is that day's average because only summaries are stored. Anything the
  /// watch has not reported yet keeps its sample value so the face never reads
  /// as empty.
  Stream<FaceLiveData> call() =>
      Rx.combineLatest3<List<HealthDay>, int?, DateTime, FaceLiveData>(
        _observeHistory().startWith(_getHistory()),
        _observeSession()
            .map((state) => state.phase.isReady ? state.battery : null)
            .distinct(),
        Stream<DateTime>.periodic(
          tick,
          (_) => DateTime.now(),
        ).startWith(DateTime.now()),
        (days, battery, now) {
          final today = DateTime(now.year, now.month, now.day);
          final day = days.where((day) => day.date == today).firstOrNull;
          final sample = FaceLiveData.sample;
          final meters = day?.distanceMeters;
          return FaceLiveData(
            now: now,
            steps: day?.steps ?? sample.steps,
            heartRate: day?.heartAverage ?? sample.heartRate,
            calories: day?.calories ?? sample.calories,
            distanceKm: meters == null ? sample.distanceKm : meters / 1000,
            battery: battery ?? sample.battery,
          );
        },
      );
}

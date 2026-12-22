import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/face_live_data.dart';
import 'package:ultima_companion/features/watch_faces/domain/usecases/observe_face_live_data_use_case.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/face_live_cubit.dart';

class _Observe extends Mock implements ObserveFaceLiveDataUseCase {}

class FaceLiveHarness {
  FaceLiveHarness() {
    final observe = _Observe();
    when(observe.call).thenAnswer((_) => source.stream);
    cubit = FaceLiveCubit(observe: observe);
    addTearDown(() async {
      await cubit.close();
      await source.close();
    });
  }

  final StreamController<FaceLiveData> source =
      StreamController<FaceLiveData>.broadcast();
  late final FaceLiveCubit cubit;
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/face_live_data.dart';
import '../../domain/usecases/observe_face_live_data_use_case.dart';

@injectable
class FaceLiveCubit extends Cubit<FaceLiveData> {
  FaceLiveCubit({required ObserveFaceLiveDataUseCase observe})
    : super(FaceLiveData.sample) {
    _subscription = observe().listen(emit);
  }

  late final StreamSubscription<FaceLiveData> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

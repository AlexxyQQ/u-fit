import 'package:bloc_test/bloc_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/features/connected_apps/domain/entities/connected_apps_overview.dart';
import 'package:ultima_companion/features/connected_apps/presentation/bloc/connected_apps_cubit.dart';

class ConnectedAppsCubitStub extends MockCubit<ConnectedAppsState>
    implements ConnectedAppsCubit {
  static void register(GetIt locator) {
    final cubit = ConnectedAppsCubitStub();
    when(
      () => cubit.state,
    ).thenReturn(ConnectedAppsState(overview: ConnectedAppsOverview.initial()));
    when(cubit.load).thenAnswer((_) async {});
    locator.registerFactory<ConnectedAppsCubit>(() => cubit);
  }
}

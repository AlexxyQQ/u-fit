import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../watch_faces/presentation/bloc/face_live_cubit.dart';
import '../../../../watch_faces/presentation/bloc/watch_faces_bloc.dart';
import '../../../../watch_faces/presentation/views/widgets/watch_faces/widgets_exports.dart';

@RoutePage()
class FacesTabScreen extends StatelessWidget implements AutoRouteWrapper {
  const FacesTabScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<WatchFacesBloc>(
        create: (_) =>
            context.read<GetIt>()<WatchFacesBloc>()
              ..add(const WatchFacesStarted()),
      ),
      // The ready-made faces draw their previews from it.
      BlocProvider<FaceLiveCubit>(
        create: (_) => context.read<GetIt>()<FaceLiveCubit>(),
      ),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const FacesBody(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.sm,
      AppSpacing.xl,
      // #dash-scroll-body 108 + .dash-subview 20.
      TabDock.clearance + AppSpacing.xl,
    ),
  );
}

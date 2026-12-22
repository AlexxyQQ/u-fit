import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../bloc/face_live_cubit.dart';
import '../../bloc/watch_faces_bloc.dart';
import '../widgets/watch_faces/widgets_exports.dart';

@RoutePage()
class WatchFacesScreen extends StatelessWidget implements AutoRouteWrapper {
  const WatchFacesScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WatchFacesBloc>(
          create: (_) =>
              context.read<GetIt>()<WatchFacesBloc>()
                ..add(const WatchFacesStarted()),
        ),
        BlocProvider<FaceLiveCubit>(
          create: (_) => context.read<GetIt>()<FaceLiveCubit>(),
        ),
      ],
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          Semantics(
            identifier: 'watch_faces_refresh_button',
            child: IconButton(
              key: const Key('watch_faces_refresh_button'),
              tooltip: LocaleKeys.features_watchFaces_refresh.tr(),
              icon: const Icon(Icons.refresh),
              onPressed: () => context.read<WatchFacesBloc>().add(
                const WatchFacesRefreshed(),
              ),
            ),
          ),
        ],
      ),
      body: const FacesBody(padding: EdgeInsets.all(AppSpacing.lg)),
    );
  }
}

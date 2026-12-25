import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../features/app_settings/presentation/bloc/locale_cubit.dart';
import '../../features/app_settings/presentation/bloc/theme_cubit.dart';
import '../../features/phone_events/presentation/bloc/phone_events_bloc.dart';
import '../../features/watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../features/weather/presentation/bloc/weather_bloc.dart';
import '../background/app_services.dart';

class GlobalBlocProvider extends StatelessWidget {
  const GlobalBlocProvider({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<LocaleCubit>(
        create: (_) =>
            context.read<GetIt>()<LocaleCubit>(param1: context.locale),
      ),
      BlocProvider<ThemeCubit>(
        create: (_) => context.read<GetIt>()<ThemeCubit>(),
      ),
      BlocProvider<WatchConnectionBloc>.value(
        value: context.read<GetIt>()<AppServices>().connection,
      ),
      BlocProvider<PhoneEventsBloc>.value(
        value: context.read<GetIt>()<AppServices>().phoneEvents,
      ),
      BlocProvider<WeatherBloc>.value(
        value: context.read<GetIt>()<AppServices>().weather,
      ),
    ],
    child: child,
  );
}

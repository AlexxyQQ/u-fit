import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../exercise/presentation/bloc/exercise_bloc.dart';
import '../../../../exercise/presentation/views/widgets/exercise/widgets_exports.dart';

@RoutePage()
class ExerciseTabScreen extends StatelessWidget {
  const ExerciseTabScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ExerciseBloc>(
    create: (context) =>
        context.read<GetIt>()<ExerciseBloc>()..add(const ExerciseStarted()),
    child: const ExerciseTabBody(),
  );
}

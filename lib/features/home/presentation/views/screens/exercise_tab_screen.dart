import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../enums/dashboard_tab.dart';
import '../widgets/home/widgets_exports.dart';

@RoutePage()
class ExerciseTabScreen extends StatelessWidget {
  const ExerciseTabScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const TabPlaceholder(tab: DashboardTab.exercise);
}

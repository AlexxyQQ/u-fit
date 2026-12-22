import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../app/router/app_router.gr.dart';
import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../core/presentation/presentation_exports.dart';
import 'dashboard_link.dart';

enum DashboardTab {
  watch,
  faces,
  exercise,
  settings;

  String get titleIdentifier => this == watch ? 'home_title' : '${name}_title';

  String get label => switch (this) {
    watch => LocaleKeys.features_home_tabs_watch_label,
    faces => LocaleKeys.features_home_tabs_faces_label,
    exercise => LocaleKeys.features_home_tabs_exercise_label,
    settings => LocaleKeys.features_home_tabs_settings_label,
  }.tr();

  String get kicker => switch (this) {
    watch => LocaleKeys.features_home_tabs_watch_kicker,
    faces => LocaleKeys.features_home_tabs_faces_kicker,
    exercise => LocaleKeys.features_home_tabs_exercise_kicker,
    settings => LocaleKeys.features_home_tabs_settings_kicker,
  }.tr();

  String get title => switch (this) {
    watch => LocaleKeys.features_home_tabs_watch_title,
    faces => LocaleKeys.features_home_tabs_faces_title,
    exercise => LocaleKeys.features_home_tabs_exercise_title,
    settings => LocaleKeys.features_home_tabs_settings_title,
  }.tr();

  String get placeholderMessage => links.isEmpty
      ? LocaleKeys.features_home_placeholder_empty.tr()
      : LocaleKeys.features_home_placeholder_message.tr();

  DockGlyph get glyph => switch (this) {
    watch => DockGlyph.watch,
    faces => DockGlyph.faces,
    exercise => DockGlyph.exercise,
    settings => DockGlyph.settings,
  };

  PageRouteInfo<void> get route => switch (this) {
    watch => const WatchTabRoute(),
    faces => const FacesTabRoute(),
    exercise => const ExerciseTabRoute(),
    settings => const SettingsTabRoute(),
  };

  List<DashboardLink> get links => switch (this) {
    watch => const [
      DashboardLink.watchConnection,
      DashboardLink.phoneEvents,
      DashboardLink.health,
      DashboardLink.weather,
      DashboardLink.camera,
    ],
    faces || exercise => const [],
    settings => const [DashboardLink.watchSettings, DashboardLink.watchTest],
  };
}

import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
// ignore: implementation_imports
import 'package:easy_localization/src/localization.dart';
// ignore: implementation_imports
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:ultima_companion/app/theme/app_theme.dart';

void loadTestTranslations() {
  EasyLocalization.logger.enableBuildModes = [];
  final json =
      jsonDecode(File('assets/translations/en-GB.json').readAsStringSync())
          as Map<String, dynamic>;
  Localization.load(const Locale('en', 'GB'), translations: Translations(json));
}

Widget routerApp(
  RouterConfig<Object> config, {
  GetIt? locator,
  bool still = false,
}) {
  final app = MaterialApp.router(
    theme: AppTheme.light,
    routerConfig: config,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: child!,
    ),
  );
  return locator == null
      ? app
      : RepositoryProvider<GetIt>.value(value: locator, child: app);
}

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../app/router/app_router.gr.dart';
import '../../../../../config/constants/gen/assets.gen.dart';
import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../app_settings/domain/usecases/get_app_preferences_use_case.dart';

@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _navigate());
  }

  void _navigate() {
    if (!mounted) {
      return;
    }
    final router = context.router;
    final splash = RouteData.of(context);
    if (router.currentChild != splash) {
      router.removeRoute(splash);
      return;
    }
    final preferences = context.read<GetIt>()<GetAppPreferencesUseCase>()();
    unawaited(
      router.replace(
        preferences.hasOnboarded ? const HomeRoute() : const OnboardingRoute(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppContent(
        alignment: Alignment.center,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                identifier: 'splash_logo',
                image: true,
                label: LocaleKeys.features_splash_logoLabel.tr(),
                excludeSemantics: true,
                child: Image.asset(
                  Assets.images.logo.path,
                  key: const Key('splash_logo'),
                  width: 120,
                  height: 120,
                ),
              ),
              const SizedBox(height: 24),
              const ExcludeSemantics(
                child: CircularProgressIndicator(key: Key('splash_loader')),
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  LocaleKeys.features_splash_loading.tr(),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

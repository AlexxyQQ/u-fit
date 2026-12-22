import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../app_settings/presentation/bloc/theme_cubit.dart';
import '../../../../../watch_faces/domain/entities/active_watch_face.dart';
import '../../../bloc/watch_dashboard_cubit.dart';
import '../../../enums/dashboard_notice.dart';
import 'active_face_dial.dart';
import 'hero_pedestal.dart';
import 'sonar_rings.dart';
import 'watch_crown.dart';

class DashboardHero extends StatefulWidget {
  const DashboardHero({
    required this.ready,
    required this.faceName,
    this.face,
    super.key,
  });

  static const double size = 214;
  static const double stage = 236;
  static const int reach = 720;
  static const int step = 1;

  final bool ready;
  final String faceName;
  final ActiveWatchFace? face;

  @override
  State<DashboardHero> createState() => _DashboardHeroState();
}

class _DashboardHeroState extends State<DashboardHero> {
  static const double _lean = 18;
  static const double _crownOverhang = 11;

  double _minutes = 0;
  Offset _tilt = Offset.zero;
  double? _glint;
  int _pings = 0;

  void _aim(Offset local, Size stage) {
    if (AppMotion.reduced(context)) {
      return;
    }
    final nx = (local.dx / stage.width - 0.5) * 2;
    final ny = (local.dy / stage.height - 0.5) * 2;
    setState(() {
      _tilt = Offset(nx.clamp(-1, 1).toDouble(), ny.clamp(-1, 1).toDouble());
      _glint = 125 + _tilt.dx * 35;
    });
  }

  void _level() => setState(() => _tilt = Offset.zero);

  void _set(double minutes) {
    final next = minutes
        .clamp(-DashboardHero.reach, DashboardHero.reach)
        .toDouble();
    if (next != _minutes) {
      FeedbackScope.cue(context, cue: FeedbackCue.detent);
    }
    setState(() => _minutes = next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shift = Duration(minutes: _minutes.round());
    final clock = DateFormat.Hm(Localizations.localeOf(context).toString());
    final now = DateTime.now().add(shift);
    const step = Duration(minutes: DashboardHero.step);
    final time = clock.format(now);
    final moved = shift != Duration.zero;
    final aura = scheme.primary;
    return Column(
      spacing: AppSpacing.lg,
      children: [
        BlocListener<WatchDashboardCubit, WatchDashboardState>(
          listenWhen: (previous, current) =>
              previous.noticeCount != current.noticeCount &&
              current.notice == DashboardNotice.buzzing,
          listener: (context, _) => setState(() => _pings++),
          child: Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stage = Size(constraints.maxWidth, DashboardHero.stage);
                return Listener(
                  onPointerDown: (event) => _aim(event.localPosition, stage),
                  onPointerMove: (event) => _aim(event.localPosition, stage),
                  onPointerUp: (_) => _level(),
                  onPointerCancel: (_) => _level(),
                  child: SizedBox(
                    height: stage.height,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // `.dash-aura`: inset -24px -20px, closest-side circle.
                        ExcludeSemantics(
                          child: Opacity(
                            opacity: widget.ready ? 1 : 0.15,
                            child: SizedBox.square(
                              dimension: DashboardHero.stage + 48,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    colors: [
                                      aura.withValues(alpha: 0.6),
                                      aura.withValues(alpha: 0.26),
                                      aura.withValues(alpha: 0),
                                    ],
                                    stops: const [0.58, 0.76, 1],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: HeroPedestal(),
                          ),
                        ),
                        SonarRings(pings: _pings),
                        TweenAnimationBuilder<Offset>(
                          tween: Tween(end: _tilt),
                          duration: AppMotion.fast,
                          curve: AppMotion.smooth,
                          builder: (context, tilt, child) => Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, -1 / 1200)
                              ..rotateY(tilt.dx * _lean * pi / 180)
                              ..rotateX(-tilt.dy * _lean * pi / 180),
                            child: child,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              // Bezel plus the crown's grab area each side.
                              width:
                                  DashboardHero.size +
                                  2 * (_crownOverhang + WatchCrown.reach),
                              height: DashboardHero.size,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    left: _crownOverhang + WatchCrown.reach,
                                    child: _Bezel(
                                      sheen: _glint,
                                      semanticLabel: LocaleKeys
                                          .features_home_dashboard_preview
                                          .tr(),
                                      child: _OfflineFilter(
                                        offline: !widget.ready,
                                        child: ActiveFaceDial(
                                          face: widget.face,
                                          accent: Color(
                                            context.select<ThemeCubit, int>(
                                              (cubit) => cubit.state.seed,
                                            ),
                                          ),
                                          shift: shift,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top:
                                        (DashboardHero.size -
                                            WatchCrown.height) /
                                        2,
                                    child: WatchCrown(
                                      label: LocaleKeys
                                          .features_home_dashboard_crown
                                          .tr(),
                                      value: time,
                                      increasedValue: clock.format(
                                        now.add(step),
                                      ),
                                      decreasedValue: clock.format(
                                        now.subtract(step),
                                      ),
                                      onStep: (direction) => _set(
                                        _minutes +
                                            direction *
                                                DashboardHero.step.toDouble(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.ready || widget.face != null)
          Text(
            widget.faceName,
            key: const Key('dashboard_face_name'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            Text(
              moved
                  ? LocaleKeys.features_home_dashboard_previewing.tr(
                      namedArgs: {'time': time},
                    )
                  : LocaleKeys.features_home_dashboard_crownHint.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (moved)
              Semantics(
                identifier: 'dashboard_back_to_now',
                button: true,
                child: TextButton(
                  key: const Key('dashboard_back_to_now'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: EdgeInsets.zero,
                    foregroundColor: scheme.primary,
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 13,
                    ),
                  ),
                  onPressed: () => setState(() => _minutes = 0),
                  child: Text(
                    LocaleKeys.features_home_dashboard_backToNow.tr(),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// `.titanium-bezel` + `.circular-oled-screen` + `.sapphire-sheen-layer`.
class _Bezel extends StatelessWidget {
  const _Bezel({
    required this.sheen,
    required this.semanticLabel,
    required this.child,
  });

  final double? sheen;
  final String semanticLabel;
  final Widget child;

  static const double _padding = 11;
  static const double _sheenInset = 8;

  static LinearGradient _glint(double degrees) {
    final radians = degrees * pi / 180;
    final reach = sin(radians).abs() + cos(radians).abs();
    final heading = Alignment(sin(radians) * reach, -cos(radians) * reach);
    const white = Color(0x00FFFFFF);
    const sky = Color(0x00A0D2FF);
    return LinearGradient(
      begin: -heading,
      end: heading,
      colors: [
        white,
        white,
        Colors.white.withValues(alpha: 0.32),
        sky.withValues(alpha: 0.16),
        sky,
        sky,
      ],
      stops: const [0, 0.24, 0.48, 0.55, 0.76, 1],
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: DashboardHero.size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: WatchCrown.titanium(
            brightness: Theme.of(context).brightness,
            degrees: Theme.of(context).brightness == Brightness.dark
                ? 135
                : 145,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0xA6000000),
              blurRadius: 54,
              offset: Offset(0, 26),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(_padding),
              child: ClipOval(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      colors: [Color(0x00000000), Color(0x99000000)],
                      stops: [0.8, 1],
                    ),
                  ),
                  child: ColoredBox(
                    color: WatchColors.screen,
                    child: SizedBox.expand(child: child),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(_sheenInset),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: sheen == null
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(alpha: 0.24),
                                Colors.white.withValues(alpha: 0),
                              ],
                              stops: const [0, 0.48],
                            )
                          : _glint(sheen!),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// `#view-dashboard.offline #dash-watch-dial`: grayscale(1) brightness(.5),
/// eased over 0.35s.
class _OfflineFilter extends StatelessWidget {
  const _OfflineFilter({required this.offline, required this.child});

  final bool offline;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: offline ? 1 : 0),
    duration: const Duration(milliseconds: 350),
    curve: Curves.ease,
    child: child,
    builder: (context, t, child) {
      double mix(double identity, double grey) =>
          identity + (grey - identity) * t;
      const luma = [0.2126, 0.7152, 0.0722];
      return ColorFiltered(
        colorFilter: ColorFilter.matrix([
          for (var out = 0; out < 3; out++) ...[
            for (var channel = 0; channel < 3; channel++)
              mix(out == channel ? 1 : 0, luma[channel] * 0.5),
            0,
            0,
          ],
          0,
          0,
          0,
          1,
          0,
        ]),
        child: child,
      );
    },
  );
}

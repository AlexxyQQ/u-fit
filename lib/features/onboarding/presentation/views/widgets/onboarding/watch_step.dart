import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../../watch_connection/presentation/views/widgets/watch_connection/widgets_exports.dart';
import '../../../../domain/enums/onboarding_step.dart';
import '../../../enums/onboarding_step_content.dart';
import 'step_layout.dart';
import 'watch_hero.dart';
import 'watch_status.dart';

class WatchStep extends StatelessWidget {
  const WatchStep({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<WatchConnectionBloc, WatchConnectionState>(
      builder: (context, state) => StepLayout(
        headline: OnboardingStep.watch.headline,
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    TickRing(
                      size: 322,
                      searching: state.isScanning || state.isBusy,
                      complete: state.isReady,
                      child: WatchHero(size: 220, dimmed: !state.isReady),
                    ),
                    if (state.isReady)
                      Transform.translate(
                        offset: const Offset(78, 78),
                        child: Notch(
                          active: true,
                          child: CircleAvatar(
                            radius: 27,
                            backgroundColor: scheme.tertiary,
                            child: DrawCheck(color: scheme.onTertiary),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WatchStatus(state: state),
              if (state.canConnect)
                for (final watch in state.compatibleWatches)
                  DiscoveredWatchTile(
                    watch: watch,
                    onTap: () => context.read<WatchConnectionBloc>().add(
                      WatchConnectRequested(id: watch.id, name: watch.name),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

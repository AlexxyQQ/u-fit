import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../home/presentation/views/widgets/dashboard/widgets_exports.dart';
import '../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../bloc/camera_remote_cubit.dart';
import '../../enums/camera_remote_result.dart';
import '../widgets/camera_remote/widgets_exports.dart';

@RoutePage()
class CameraRemoteScreen extends StatefulWidget implements AutoRouteWrapper {
  const CameraRemoteScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider<CameraRemoteCubit>(
    create: (_) {
      final cubit = context.read<GetIt>()<CameraRemoteCubit>();
      unawaited(cubit.start());
      return cubit;
    },
    child: this,
  );

  @override
  State<CameraRemoteScreen> createState() => _CameraRemoteScreenState();
}

class _CameraRemoteScreenState extends State<CameraRemoteScreen>
    with WidgetsBindingObserver {
  CameraController? _camera;
  bool _unavailable = false;
  bool _taking = false;
  int _flashes = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_camera == null) {
        unawaited(_open());
      }
    } else if (state == AppLifecycleState.paused) {
      unawaited(_camera?.dispose());
      setState(() => _camera = null);
    }
  }

  Future<void> _open() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('none', null);
      }
      final controller = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _unavailable = false;
      });
    } on Exception {
      if (mounted) {
        setState(() => _unavailable = true);
      }
    }
  }

  Future<void> _take() async {
    final camera = _camera;
    if (camera == null || _taking) {
      return;
    }
    _taking = true;
    FeedbackScope.cue(context, cue: FeedbackCue.thock);
    setState(() => _flashes++);
    final cubit = context.read<CameraRemoteCubit>();
    String? path;
    try {
      path = (await camera.takePicture()).path;
    } on CameraException {
      path = null;
    }
    await cubit.save(path: path);
    _taking = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    final theme = Theme.of(context);
    final connection = context.watch<WatchConnectionBloc>().state;
    final ready = connection.isReady;
    final camera = _camera;
    final note = context.watch<CameraRemoteCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          identifier: 'camera_remote_title',
          header: true,
          child: Text(
            LocaleKeys.features_cameraRemote_title.tr(),
            key: const Key('camera_remote_title'),
          ),
        ),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<WatchConnectionBloc, WatchConnectionState>(
            listenWhen: (before, after) => !before.isReady && after.isReady,
            listener: (context, _) =>
                unawaited(context.read<CameraRemoteCubit>().start()),
          ),
          BlocListener<CameraRemoteCubit, CameraRemoteState>(
            listenWhen: (before, after) =>
                before.watchPresses < after.watchPresses,
            listener: (_, _) => unawaited(_take()),
          ),
        ],
        child: SafeArea(
          top: false,
          child: AppContent(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  sliver: SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.lg,
                      children: [
                        if (!ready)
                          WatchBanner(
                            state: connection,
                            offline: LocaleKeys.features_cameraRemote_banner
                                .tr(),
                          ),
                        Expanded(
                          child: ExcludeSemantics(
                            excluding: !_unavailable,
                            child: Viewfinder(
                              key: const Key('camera_remote_view'),
                              flashes: _flashes,
                              child: CameraFeed(
                                camera: camera,
                                unavailable: _unavailable,
                                message: LocaleKeys
                                    .features_cameraRemote_unavailable
                                    .tr(),
                              ),
                            ),
                          ),
                        ),
                        Semantics(
                          key: const Key('camera_remote_note'),
                          container: true,
                          liveRegion: true,
                          label: note.noteKey(connected: ready).tr(),
                          child: CameraLink(
                            linked: note.linked(connected: ready),
                            saved: note.result == CameraRemoteResult.saved,
                          ),
                        ),
                        if (ready && note.result == CameraRemoteResult.failed)
                          ExcludeSemantics(
                            child: Text(
                              LocaleKeys.features_cameraRemote_failed.tr(),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                        RaisedButton(
                          identifier: 'camera_remote_shutter',
                          label: LocaleKeys.features_cameraRemote_take.tr(),
                          onPressed: camera == null || !ready
                              ? null
                              : () => unawaited(_take()),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

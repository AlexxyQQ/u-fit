import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../home/presentation/views/widgets/home/page_head.dart';
import '../../../domain/entities/face_template.dart';
import '../../bloc/face_designer_cubit.dart';
import '../../bloc/face_live_cubit.dart';
import '../../bloc/watch_faces_bloc.dart';
import '../widgets/face_designer/widgets_exports.dart';
import 'previous_studio_screen.dart';

@RoutePage()
class CustomWatchFaceScreen extends StatefulWidget implements AutoRouteWrapper {
  const CustomWatchFaceScreen({this.slot, this.template, super.key});

  final int? slot;

  /// A ready-made face the designer starts from instead of a blank one.
  final FaceTemplate? template;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<WatchFacesBloc>(
        create: (_) =>
            context.read<GetIt>()<WatchFacesBloc>()
              ..add(const WatchFacesStarted()),
      ),
      BlocProvider<FaceDesignerCubit>(
        create: (_) {
          final cubit = context.read<GetIt>()<FaceDesignerCubit>();
          unawaited(cubit.open(slot: slot));
          final start = template;
          if (start != null) {
            cubit.startFromDesign(
              design: start.design,
              name: 'features.watchFaces.templates.${start.id}'.tr(),
            );
          }
          return cubit;
        },
      ),
      BlocProvider<FaceLiveCubit>(
        create: (_) => context.read<GetIt>()<FaceLiveCubit>(),
      ),
    ],
    child: this,
  );

  @override
  State<CustomWatchFaceScreen> createState() => _CustomWatchFaceScreenState();
}

class _CustomWatchFaceScreenState extends State<CustomWatchFaceScreen> {
  bool _previous = false;

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    if (_previous) {
      return PreviousStudioScreen(
        onBack: () {
          context.read<WatchFacesBloc>().add(
            const WatchFacesCompanionSlotsRefreshed(),
          );
          setState(() => _previous = false);
        },
      );
    }
    final media = MediaQuery.of(context);
    final compact = media.size.height < media.textScaler.scale(700);
    final typing = media.viewInsets.bottom > 0;
    return MultiBlocListener(
      listeners: [
        BlocListener<WatchFacesBloc, WatchFacesState>(
          listenWhen: (previous, current) =>
              previous.noticeCount != current.noticeCount,
          listener: (context, state) => ModalService.showToast(
            context: context,
            message: state.notice!.message,
            tone: state.notice!.tone,
          ),
        ),
        BlocListener<FaceDesignerCubit, FaceDesignerState>(
          listenWhen: (previous, current) => previous.copies != current.copies,
          listener: (context, state) => ModalService.showToast(
            context: context,
            message: 'features.watchFaces.designer.copyToast'.tr(
              namedArgs: {'name': state.copiedFrom!},
            ),
          ),
        ),
        BlocListener<FaceDesignerCubit, FaceDesignerState>(
          listenWhen: (previous, current) => previous.errors != current.errors,
          listener: (context, state) => ModalService.showToast(
            context: context,
            message: 'features.watchFaces.editor.error'.tr(),
            tone: StatusTone.error,
          ),
        ),
      ],
      child: BlocBuilder<FaceDesignerCubit, FaceDesignerState>(
        builder: (context, state) {
          final uploading = context.select<WatchFacesBloc, bool>(
            (bloc) => bloc.state.isUploading,
          );
          final title = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackLink(
                identifier: 'face_designer_back',
                label: 'features.watchFaces.designer.back'.tr(),
              ),
              PageHead(
                identifier: 'face_designer_title',
                title: 'features.watchFaces.faces.design'.tr(),
              ),
            ],
          );
          final head = DesignerHead(
            state: state,
            previewSize: typing ? 96 : 172,
            stacked: compact,
          );
          final strip = FacePartStrip(selected: state.part);
          final bar = DesignerApplyBar(
            state: state,
            onPrevious: () => setState(() => _previous = true),
          );
          // `#view-dashboard.face-studio-mode`: padding 4 12 14, gap 10.
          const gap = SizedBox(height: 10);
          return PopScope(
            canPop: !uploading,
            child: Scaffold(
              body: SafeArea(
                child: AppContent(
                  child: compact
                      ? ListView(
                          key: const Key('face_designer_scroll'),
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                          children: [
                            title,
                            gap,
                            head,
                            gap,
                            strip,
                            gap,
                            FacePartPanel(state: state),
                            gap,
                            bar,
                          ],
                        )
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!typing) ...[title, gap],
                              head,
                              if (!typing) ...[gap, strip],
                              gap,
                              Expanded(
                                child: FacePartPanel(
                                  state: state,
                                  scrollable: true,
                                ),
                              ),
                              if (!typing) ...[gap, bar],
                            ],
                          ),
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../app/router/app_router.gr.dart';
import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../../../core/presentation/presentation_exports.dart';
import '../../../../../home/presentation/views/widgets/dashboard/watch_banner.dart';
import '../../../../../home/presentation/views/widgets/settings/widgets_exports.dart';
import '../../../../../watch_connection/presentation/bloc/watch_connection_bloc.dart';
import '../../../../domain/entities/face_template.dart';
import '../../../bloc/watch_faces_bloc.dart';
import 'experimental_upload_card.dart';
import 'face_gallery_section.dart';
import 'face_slot_grid.dart';
import 'faces_head.dart';
import 'photo_style_card.dart';
import 'saved_designs_section.dart';

class FacesBody extends StatelessWidget {
  const FacesBody({required this.padding, super.key});

  final EdgeInsets padding;

  Future<void> _openDesigner(
    BuildContext context, {
    int? slot,
    FaceTemplate? template,
  }) async {
    final bloc = context.read<WatchFacesBloc>();
    await context.router.push(
      CustomWatchFaceRoute(slot: slot, template: template),
    );
    if (!bloc.isClosed) {
      bloc
        ..add(const WatchFacesRefreshed())
        ..add(const WatchFacesCompanionSlotsRefreshed());
    }
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context);
    final connection = context.watch<WatchConnectionBloc>().state;
    return AppContent(
      child: BlocConsumer<WatchFacesBloc, WatchFacesState>(
        listenWhen: (previous, current) =>
            previous.noticeCount != current.noticeCount,
        listener: (context, state) => ModalService.showToast(
          context: context,
          message: state.notice!.message,
          tone: state.notice!.tone,
        ),
        builder: (context, state) {
          return ListView(
            padding: padding,
            children: [
              // `.dash-subview`: a column with gap 16.
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [
                  FacesHead(onDesign: () => unawaited(_openDesigner(context))),
                  if (!connection.isReady)
                    WatchBanner(
                      state: connection,
                      offline: LocaleKeys.features_watchFaces_faces_connect
                          .tr(),
                    ),
                  if (state.isLoading) const LinearProgressIndicator(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FaceSlotGrid(state: state),
                      SettingsFootNote(
                        LocaleKeys.features_watchFaces_faces_slotsNote.tr(),
                      ),
                    ],
                  ),
                  PhotoStyleCard(state: state),
                  FaceGallerySection(
                    state: state,
                    onEdit: (template) =>
                        unawaited(_openDesigner(context, template: template)),
                  ),
                  SavedDesignsSection(
                    state: state,
                    onEdit: (slot) =>
                        unawaited(_openDesigner(context, slot: slot)),
                  ),
                  ExperimentalUploadCard(state: state),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

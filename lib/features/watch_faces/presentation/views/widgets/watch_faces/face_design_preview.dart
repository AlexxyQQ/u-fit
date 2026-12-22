import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/face_design.dart';
import '../../../../domain/entities/face_live_data.dart';
import '../../../bloc/face_live_cubit.dart';
import '../../../rendering/face_design_painter.dart';
import '../../../rendering/face_design_renderer.dart';

class FaceDesignPreview extends StatefulWidget {
  const FaceDesignPreview({
    required this.design,
    required this.accent,
    super.key,
  });

  final FaceDesign design;
  final Color accent;

  @override
  State<FaceDesignPreview> createState() => _FaceDesignPreviewState();
}

class _FaceDesignPreviewState extends State<FaceDesignPreview> {
  ui.Image? _photo;

  @override
  void initState() {
    super.initState();
    unawaited(_decode());
  }

  @override
  void didUpdateWidget(FaceDesignPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(
      oldWidget.design.background.photo,
      widget.design.background.photo,
    )) {
      unawaited(_decode());
    }
  }

  @override
  void dispose() {
    _photo?.dispose();
    super.dispose();
  }

  Future<void> _decode() async {
    final design = widget.design;
    ui.Image? image;
    try {
      image = await FaceDesignRenderer.decodePhoto(design: design);
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace, silent: true),
      );
    }
    if (!mounted ||
        !identical(design.background.photo, widget.design.background.photo)) {
      image?.dispose();
      return;
    }
    final old = _photo;
    setState(() => _photo = image);
    old?.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: RepaintBoundary(
      child: BlocBuilder<FaceLiveCubit, FaceLiveData>(
        buildWhen: (_, _) => TickerMode.valuesOf(context).enabled,
        builder: (context, live) => CustomPaint(
          painter: FaceDesignPainter(
            design: widget.design,
            accent: widget.accent,
            photo: _photo,
            live: live,
          ),
        ),
      ),
    ),
  );
}

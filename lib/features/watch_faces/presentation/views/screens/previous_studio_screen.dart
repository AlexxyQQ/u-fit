import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../../core/presentation/presentation_exports.dart';
import '../../../domain/entities/custom_face_pixels.dart';
import '../../../domain/usecases/compile_custom_face_use_case.dart';
import '../../../domain/usecases/save_companion_face_slot_use_case.dart';
import '../../bloc/watch_faces_bloc.dart';
import '../../enums/watch_faces_notice.dart';
import 'legacy_custom_watch_face_screen.dart';

class PreviousStudioScreen extends StatefulWidget {
  const PreviousStudioScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  State<PreviousStudioScreen> createState() => _PreviousStudioScreenState();
}

class _PreviousStudioScreenState extends State<PreviousStudioScreen> {
  WebViewController? _controller;
  late final CompileCustomFaceUseCase _compile;
  late final SaveCompanionFaceSlotUseCase _saveSlot;
  bool _legacy = false;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final services = context.read<GetIt>();
    _compile = services<CompileCustomFaceUseCase>();
    _saveSlot = services<SaveCompanionFaceSlotUseCase>();
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      _legacy = true;
      return;
    }
    unawaited(
      _initializeStudio().catchError((Object error) {
        if (mounted) {
          setState(() => _loading = false);
          _error();
        }
      }),
    );
  }

  Future<void> _initializeStudio() async {
    final controller = WebViewController();
    _controller = controller;
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.addJavaScriptChannel(
      'Companion',
      onMessageReceived: (message) {
        unawaited(_receive(message.message));
      },
    );
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (request) =>
            request.url.startsWith(
                  'file:///android_asset/flutter_assets/assets/watch_face_studio/',
                ) ||
                request.url.startsWith('file://') &&
                    request.url.contains('/watch_face_studio/')
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        onPageFinished: (_) {
          if (mounted) {
            setState(() => _loading = false);
          }
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true) {
            if (mounted) {
              setState(() => _loading = false);
            }
            _error();
          }
        },
      ),
    );
    await controller.loadFlutterAsset('assets/watch_face_studio/index.html');
  }

  void _error() {
    if (mounted) {
      ModalService.showToast(
        context: context,
        message: 'features.watchFaces.studio.error'.tr(),
        tone: StatusTone.error,
      );
    }
  }

  Future<void> _receive(String message) async {
    if (!mounted ||
        _busy ||
        context.read<WatchFacesBloc>().state.isUploading ||
        message.length > 3000000) {
      return;
    }
    setState(() => _busy = true);
    try {
      final value = jsonDecode(message);
      if (value is! Map<String, dynamic> ||
          value['type'] != 'snapshot' ||
          value['png'] is! String ||
          value['name'] is! String) {
        _error();
        return;
      }
      final name = (value['name'] as String).substring(
        0,
        min((value['name'] as String).length, 60),
      );
      final bytes = base64Decode(value['png'] as String);
      if (bytes.length > 2000000) {
        throw const FormatException();
      }
      final slot = await showDialog<int>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('features.watchFaces.studio.saveTitle'.tr()),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('features.watchFaces.studio.disclosure'.tr()),
                for (var i = 1; i <= 7; i++)
                  ListTile(
                    title: Text('${'features.watchFaces.studio.slot'.tr()} $i'),
                    onTap: () => Navigator.pop(context, i),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('features.watchFaces.studio.cancel'.tr()),
            ),
          ],
        ),
      );
      if (slot == null || !mounted) {
        return;
      }
      final width = value['width'];
      final height = value['height'];
      final coordinates = value['positions'];
      final sheetData = value['digits'];
      if (width is! int ||
          height is! int ||
          width < 1 ||
          height < 1 ||
          width > 100 ||
          height > 120 ||
          coordinates is! List ||
          coordinates.length != 4 ||
          sheetData is! String) {
        throw const FormatException('Invalid clock layout');
      }
      final positions = <Point<int>>[];
      for (final point in coordinates) {
        if (point is! List ||
            point.length != 2 ||
            point[0] is! int ||
            point[1] is! int) {
          throw const FormatException('Invalid digit position');
        }
        final x = point[0] as int;
        final y = point[1] as int;
        if (x < 0 || y < 0 || x + width > 466 || y + height > 466) {
          throw const FormatException('Digit outside the face');
        }
        positions.add(Point(x, y));
      }
      final source = await _decode(bytes: bytes);
      final glyphSheet = await _decode(bytes: base64Decode(sheetData));
      final digits = <Uint8List>[];
      final backgroundRecorder = ui.PictureRecorder();
      final thumbRecorder = ui.PictureRecorder();
      final thumbCanvas = Canvas(thumbRecorder)
        ..scale(280 / 466)
        ..drawImage(source, Offset.zero, Paint());
      Canvas(backgroundRecorder).drawImage(source, Offset.zero, Paint());
      try {
        for (var i = 0; i < 10; i++) {
          final recorder = ui.PictureRecorder();
          Canvas(recorder).drawImageRect(
            glyphSheet,
            Rect.fromLTWH(
              (i * width).toDouble(),
              0,
              width.toDouble(),
              height.toDouble(),
            ),
            Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
            Paint(),
          );
          digits.add(await _pixels(recorder, width, height));
        }
        const exampleTime = [1, 0, 2, 8];
        for (var i = 0; i < positions.length; i++) {
          thumbCanvas.drawImageRect(
            glyphSheet,
            Rect.fromLTWH(
              (exampleTime[i] * width).toDouble(),
              0,
              width.toDouble(),
              height.toDouble(),
            ),
            Rect.fromLTWH(
              positions[i].x.toDouble(),
              positions[i].y.toDouble(),
              width.toDouble(),
              height.toDouble(),
            ),
            Paint(),
          );
        }
      } finally {
        source.dispose();
        glyphSheet.dispose();
      }
      final compiled = await _compile(
        pixels: CustomFacePixels(
          background: await _pixels(backgroundRecorder, 466, 466),
          digits: digits,
          digitWidth: width,
          digitHeight: height,
          positions: positions,
          thumbnail: await _pixels(thumbRecorder, 280, 280),
        ),
      );
      await compiled.fold((_) async => _error(), (data) async {
        final faceId = Random.secure().nextInt(0x7ffffffe) + 1;
        final result = await _saveSlot(
          slot: slot,
          name: name,
          bytes: data,
          faceId: faceId,
        );
        result.fold((_) => _error(), (_) {
          if (!mounted) {
            return;
          }
          final bloc = context.read<WatchFacesBloc>()
            ..add(const WatchFacesCompanionSlotsRefreshed());
          final state = bloc.state;
          if (state.canAct &&
              (state.overview?.storage?.templateIds.contains(88) ?? false)) {
            bloc.add(
              WatchFacesCustomUploadRequested(bytes: data, faceId: faceId),
            );
          } else {
            _showNotice('features.watchFaces.studio.savedApplyLater'.tr());
          }
        });
      });
    } on Object {
      _error();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<ui.Image> _decode({required Uint8List bytes}) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  Future<Uint8List> _pixels(
    ui.PictureRecorder recorder,
    int width,
    int height,
  ) async {
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    image.dispose();
    picture.dispose();
    if (data == null) {
      throw StateError('Image conversion failed');
    }
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  @override
  Widget build(BuildContext context) {
    if (_legacy) {
      return LegacyCustomWatchFaceScreen(
        onBack: () {
          if (_controller != null) {
            setState(() => _legacy = false);
          } else {
            widget.onBack();
          }
        },
      );
    }
    return BlocConsumer<WatchFacesBloc, WatchFacesState>(
      listenWhen: (previous, current) =>
          previous.noticeCount != current.noticeCount &&
          (previous.isUploading ||
              current.notice == WatchFacesNotice.customApplied),
      listener: (context, state) {
        if (state.notice == WatchFacesNotice.customApplied) {
          _showNotice(state.notice!.message, tone: StatusTone.success);
        } else {
          _showNotice('features.watchFaces.studio.savedApplyLater'.tr());
        }
      },
      builder: (context, state) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !state.isUploading) {
            widget.onBack();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            leading: BackButton(
              onPressed: state.isUploading ? null : widget.onBack,
            ),
            title: Text('features.watchFaces.studio.title'.tr()),
            actions: [
              IconButton(
                tooltip: 'features.watchFaces.studio.legacy'.tr(),
                onPressed: state.isUploading || _busy
                    ? null
                    : () => setState(() => _legacy = true),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: Stack(
            children: [
              AbsorbPointer(
                absorbing: state.isUploading,
                child: WebViewWidget(controller: _controller!),
              ),
              if (_loading || _busy)
                Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'features.watchFaces.studio.loading'.tr(),
                  ),
                ),
              if (state.isUploading)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Material(
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: ProgressFillButton(
                          identifier: 'previous_studio_apply_button',
                          label: 'common.words.apply'.tr(),
                          progress: state.uploadProgress ?? 0,
                          status: state.applyStatus,
                          onPressed: null,
                          onCancel: () => context.read<WatchFacesBloc>().add(
                            const WatchFacesUploadCancelled(),
                          ),
                          cancelIdentifier: 'previous_studio_cancel_upload',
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

  void _showNotice(String message, {StatusTone tone = StatusTone.info}) =>
      ModalService.showToast(context: context, message: message, tone: tone);
}

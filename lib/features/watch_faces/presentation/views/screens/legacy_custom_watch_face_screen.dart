import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../../core/presentation/presentation_exports.dart';
import '../../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../../../domain/entities/custom_face_pixels.dart';
import '../../../domain/usecases/compile_custom_face_use_case.dart';
import '../../../domain/usecases/load_custom_face_drafts_use_case.dart';
import '../../../domain/usecases/pick_face_photo_use_case.dart';
import '../../../domain/usecases/save_custom_face_drafts_use_case.dart';
import '../../bloc/custom_face_draft_codec.dart';
import '../../bloc/watch_faces_bloc.dart';

class LegacyCustomWatchFaceScreen extends StatefulWidget {
  const LegacyCustomWatchFaceScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  State<LegacyCustomWatchFaceScreen> createState() =>
      _LegacyCustomWatchFaceScreenState();
}

class _LegacyCustomWatchFaceScreenState
    extends State<LegacyCustomWatchFaceScreen> {
  static const _layout = WatchPhotoLayout(
    timePosition: 0,
    topContent: 0,
    bottomContent: 0,
    textColor: 0,
    pictureMd5: '',
    width: 466,
    height: 466,
    thumbWidth: 280,
    thumbHeight: 280,
    compression: WatchPhotoLayout.uncompressed,
  );
  static const _colors = [
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
  ];
  static const _colorNames = [
    'white',
    'black',
    'red',
    'orange',
    'yellow',
    'green',
    'blue',
    'purple',
  ];
  final _name = TextEditingController();
  late final LoadCustomFaceDraftsUseCase _loadDrafts;
  late final SaveCustomFaceDraftsUseCase _saveDrafts;
  late final PickFacePhotoUseCase _pickPhoto;
  late final CompileCustomFaceUseCase _compile;
  List<Map<String, dynamic>> _drafts = [];
  int _background = 1;
  int _color = 0;
  int _position = 1;
  bool _bold = true;
  double _photoZoom = 1;
  Uint8List? _photo;
  ui.Image? _photoImage;
  bool _busy = false;
  int? _draftIndex;

  @override
  void initState() {
    super.initState();
    final services = context.read<GetIt>();
    _loadDrafts = services<LoadCustomFaceDraftsUseCase>();
    _saveDrafts = services<SaveCustomFaceDraftsUseCase>();
    _pickPhoto = services<PickFacePhotoUseCase>();
    _compile = services<CompileCustomFaceUseCase>();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _busy = true);
    final result = await _loadDrafts();
    if (!mounted) {
      return;
    }
    result.fold(
      (_) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('features.watchFaces.editor.error'.tr())),
      ),
      (json) => setState(
        () => _drafts = json == null
            ? []
            : CustomFaceDraftCodec.decode(source: json),
      ),
    );
    setState(() => _busy = false);
  }

  @override
  void dispose() {
    _photoImage?.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<ui.Image> _decode(Uint8List rgba) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: 466,
      height: 466,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
    return image;
  }

  Future<void> _setPhoto(Uint8List? rgba) async {
    final image = rgba == null ? null : await _decode(rgba);
    if (!mounted) {
      image?.dispose();
      return;
    }
    _photoImage?.dispose();
    setState(() {
      _photo = rgba;
      _photoImage = image;
      _photoZoom = 1;
    });
  }

  Future<void> _choosePhoto() async {
    setState(() => _busy = true);
    try {
      final result = await _pickPhoto(layout: _layout);
      await result.fold(
        (_) async {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('features.watchFaces.editor.photoError'.tr()),
              ),
            );
          }
        },
        (photo) async {
          if (photo != null) {
            await _setPhoto(photo.imageRgba);
          }
        },
      );
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('features.watchFaces.editor.photoError'.tr())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final png = await _photoImage?.toByteData(format: ui.ImageByteFormat.png);
      final draft = <String, dynamic>{
        'name': _name.text.trim(),
        'background': _background,
        'color': _color,
        'position': _position,
        'bold': _bold,
        'photoZoom': _photoZoom,
        'photo': png == null
            ? null
            : base64Encode(
                png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
              ),
      };
      final next = List<Map<String, dynamic>>.of(_drafts);
      if (_draftIndex == null) {
        next.add(draft);
      } else {
        next[_draftIndex!] = draft;
      }
      final result = await _saveDrafts(json: jsonEncode(next));
      if (result.isLeft()) {
        throw StateError('Draft save failed');
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _drafts = next;
        _draftIndex ??= next.length - 1;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('features.watchFaces.editor.saved'.tr())),
      );
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('features.watchFaces.editor.error'.tr())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _open(int index) async {
    setState(() => _busy = true);
    try {
      final draft = _drafts[index];
      final encoded = draft['photo'] as String?;
      Uint8List? rgba;
      if (encoded != null) {
        final codec = await ui.instantiateImageCodec(
          base64Decode(encoded),
          targetWidth: 466,
          targetHeight: 466,
        );
        final image = (await codec.getNextFrame()).image;
        final data = await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        image.dispose();
        codec.dispose();
        if (data == null) {
          throw const FormatException();
        }
        rgba = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      }
      await _setPhoto(rgba);
      if (!mounted) {
        return;
      }
      setState(() {
        _draftIndex = index;
        _name.text = draft['name'] is String ? draft['name'] as String : '';
        _background = draft['background'] as int;
        _color = draft['color'] as int;
        _position = draft['position'] as int;
        _bold = draft['bold'] as bool;
        final zoom = draft['photoZoom'];
        _photoZoom = zoom is num && zoom.isFinite
            ? zoom.clamp(1, 2.5).toDouble()
            : 1;
      });
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('features.watchFaces.editor.error'.tr())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _delete(int index) async {
    setState(() => _busy = true);
    final next = List<Map<String, dynamic>>.of(_drafts)..removeAt(index);
    try {
      final result = await _saveDrafts(json: jsonEncode(next));
      if (result.isLeft()) {
        throw StateError('Draft save failed');
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _drafts = next;
        final selected = _draftIndex;
        if (selected != null && selected >= index) {
          _draftIndex = selected == index ? null : selected - 1;
        }
      });
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('features.watchFaces.editor.error'.tr())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  int get _timeY => [105, 180, 260][_position];
  List<Point<int>> get _positions =>
      List.generate(4, (i) => Point(75 + i * 79, _timeY));

  void _backgroundCanvas(Canvas canvas, double side) {
    canvas.drawColor(_colors[_background], BlendMode.src);
    final image = _photoImage;
    if (image != null) {
      canvas.drawImageRect(
        image,
        _photoCrop(zoom: _photoZoom),
        Rect.fromLTWH(0, 0, side, side),
        Paint()..filterQuality = FilterQuality.high,
      );
    }
  }

  Future<Uint8List> _pixels(
    ui.PictureRecorder recorder,
    int width,
    int height,
  ) async {
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    image.dispose();
    picture.dispose();
    if (bytes == null) {
      throw StateError('Image conversion failed');
    }
    return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
  }

  void _drawDigit(Canvas canvas, String digit, double x, double y) {
    final painter = TextPainter(
      text: TextSpan(
        text: digit,
        style: TextStyle(
          color: _colors[_color],
          fontSize: 92,
          fontWeight: _bold ? FontWeight.bold : FontWeight.normal,
          height: 1,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: 79);
    painter
      ..paint(canvas, Offset(x + (79 - painter.width) / 2, y))
      ..dispose();
  }

  Future<void> _install() async {
    setState(() => _busy = true);
    try {
      final backgroundRecorder = ui.PictureRecorder();
      _backgroundCanvas(Canvas(backgroundRecorder), 466);
      final background = await _pixels(backgroundRecorder, 466, 466);
      final digits = <Uint8List>[];
      for (var i = 0; i < 10; i++) {
        final recorder = ui.PictureRecorder();
        _drawDigit(Canvas(recorder), '$i', 0, 0);
        digits.add(await _pixels(recorder, 79, 110));
      }
      final thumbRecorder = ui.PictureRecorder();
      final thumb = Canvas(thumbRecorder)..scale(280 / 466);
      _backgroundCanvas(thumb, 466);
      for (var i = 0; i < 4; i++) {
        _drawDigit(
          thumb,
          '1028'[i],
          _positions[i].x.toDouble(),
          _positions[i].y.toDouble(),
        );
      }
      final thumbnail = await _pixels(thumbRecorder, 280, 280);
      final compiled = await _compile(
        pixels: CustomFacePixels(
          background: background,
          digits: digits,
          digitWidth: 79,
          digitHeight: 110,
          positions: _positions,
          thumbnail: thumbnail,
        ),
      );
      if (!mounted) {
        return;
      }
      compiled.fold(
        (_) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('features.watchFaces.editor.error'.tr())),
        ),
        (bytes) {
          context.read<WatchFacesBloc>().add(
            WatchFacesCustomUploadRequested(
              bytes: bytes,
              faceId: DateTime.now().millisecondsSinceEpoch ~/ 1000,
            ),
          );
        },
      );
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('features.watchFaces.editor.error'.tr())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text('features.watchFaces.editor.title'.tr()),
      ),
      body: BlocConsumer<WatchFacesBloc, WatchFacesState>(
        listenWhen: (previous, current) =>
            previous.noticeCount != current.noticeCount,
        listener: (context, state) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.notice!.message))),
        builder: (context, state) => AbsorbPointer(
          absorbing: _busy,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: ClipOval(
                    child: CustomPaint(
                      painter: _FacePreview(
                        image: _photoImage,
                        zoom: _photoZoom,
                        background: _colors[_background],
                        color: _colors[_color],
                        position: _timeY,
                        bold: _bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _choosePhoto,
                    icon: const Icon(Icons.photo_outlined),
                    label: Text('features.watchFaces.editor.photo'.tr()),
                  ),
                  if (_photo != null)
                    TextButton(
                      onPressed: () => _setPhoto(null),
                      child: Text(
                        'features.watchFaces.editor.removePhoto'.tr(),
                      ),
                    ),
                ],
              ),
              if (_photoImage != null) ...[
                Text('features.watchFaces.editor.photoZoom'.tr()),
                Slider(
                  key: const Key('custom_face_photo_zoom'),
                  min: 1,
                  max: 2.5,
                  value: _photoZoom,
                  onChanged: (zoom) => setState(() => _photoZoom = zoom),
                ),
              ],
              Semantics(
                identifier: 'custom_face_new_button',
                child: OutlinedButton(
                  key: const Key('custom_face_new_button'),
                  onPressed: () async {
                    await _setPhoto(null);
                    if (!mounted) {
                      return;
                    }
                    setState(() {
                      _draftIndex = null;
                      _name.clear();
                      _background = 1;
                      _color = 0;
                      _position = 1;
                      _bold = true;
                    });
                  },
                  child: Text('features.watchFaces.editor.newDraft'.tr()),
                ),
              ),
              Text(
                'features.watchFaces.editor.presets'.tr(),
                style: theme.textTheme.titleSmall,
              ),
              Wrap(
                spacing: 8,
                children: List.generate(
                  7,
                  (i) => ActionChip(
                    tooltip:
                        '${'features.watchFaces.editor.presets'.tr()} ${i + 1}',
                    label: Text('${i + 1}'),
                    onPressed: () => setState(() {
                      _draftIndex = null;
                      _background = [1, 4, 6, 7, 2, 0, 5][i];
                      _color = [0, 1, 0, 0, 0, 1, 1][i];
                      _position = i % 3;
                      _bold = i.isEven;
                    }),
                  ),
                ),
              ),
              Text(
                'features.watchFaces.editor.timePosition'.tr(),
                style: theme.textTheme.titleSmall,
              ),
              Wrap(
                spacing: 8,
                children: List.generate(
                  3,
                  (i) => ChoiceChip(
                    label: Text(
                      'features.watchFaces.editor.${['top', 'center', 'bottom'][i]}'
                          .tr(),
                    ),
                    selected: _position == i,
                    onSelected: (_) => setState(() => _position = i),
                  ),
                ),
              ),
              Text(
                'features.watchFaces.editor.style'.tr(),
                style: theme.textTheme.titleSmall,
              ),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('features.watchFaces.editor.regular'.tr()),
                    selected: !_bold,
                    onSelected: (_) => setState(() => _bold = false),
                  ),
                  ChoiceChip(
                    label: Text('features.watchFaces.editor.bold'.tr()),
                    selected: _bold,
                    onSelected: (_) => setState(() => _bold = true),
                  ),
                ],
              ),
              Text(
                'features.watchFaces.editor.color'.tr(),
                style: theme.textTheme.titleSmall,
              ),
              Wrap(
                spacing: 8,
                children: List.generate(
                  _colors.length,
                  (i) => ChoiceChip(
                    label: Semantics(
                      label:
                          'features.watchFaces.editor.colors.${_colorNames[i]}'
                              .tr(),
                      child: Icon(Icons.circle, color: _colors[i]),
                    ),
                    selected: _color == i,
                    onSelected: (_) => setState(() => _color = i),
                  ),
                ),
              ),
              Text(
                'features.watchFaces.editor.background'.tr(),
                style: theme.textTheme.titleSmall,
              ),
              Wrap(
                spacing: 8,
                children: List.generate(
                  _colors.length,
                  (i) => ChoiceChip(
                    label: Semantics(
                      label:
                          'features.watchFaces.editor.colors.${_colorNames[i]}'
                              .tr(),
                      child: Icon(Icons.circle, color: _colors[i]),
                    ),
                    selected: _background == i,
                    onSelected: (_) => setState(() => _background = i),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('custom_face_name'),
                controller: _name,
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: 'features.watchFaces.editor.name'.tr(),
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  Semantics(
                    identifier: 'custom_face_save_button',
                    child: OutlinedButton(
                      key: const Key('custom_face_save_button'),
                      onPressed: _save,
                      child: Text('features.watchFaces.editor.save'.tr()),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: ProgressFillButton(
                      identifier: 'custom_face_apply_button',
                      label: 'features.watchFaces.editor.install'.tr(),
                      progress: state.uploadProgress ?? 0,
                      status: state.applyStatus,
                      onCancel: () => context.read<WatchFacesBloc>().add(
                        const WatchFacesUploadCancelled(),
                      ),
                      cancelIdentifier: 'custom_face_cancel_upload',
                      onPressed:
                          state.canAct &&
                              !_busy &&
                              (state.overview?.storage?.templateIds.contains(
                                    88,
                                  ) ??
                                  false)
                          ? _install
                          : null,
                    ),
                  ),
                ],
              ),
              if (!state.isReady)
                Text('features.watchFaces.editor.connectToInstall'.tr())
              else if (!state.isLoading &&
                  !(state.overview?.storage?.templateIds.contains(88) ?? false))
                Text('features.watchFaces.editor.unsupported'.tr()),
              if (_busy) const LinearProgressIndicator(),
              if (_drafts.isNotEmpty) ...[
                Text(
                  'features.watchFaces.editor.drafts'.tr(),
                  style: theme.textTheme.titleMedium,
                ),
                for (var i = 0; i < _drafts.length; i++)
                  ListTile(
                    title: Text(
                      (_drafts[i]['name'] is String &&
                              (_drafts[i]['name'] as String).isNotEmpty)
                          ? _drafts[i]['name'] as String
                          : '${'features.watchFaces.editor.unnamed'.tr()} ${i + 1}',
                    ),
                    onTap: () => _open(i),
                    trailing: IconButton(
                      tooltip: 'features.watchFaces.editor.delete'.tr(),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(i),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Rect _photoCrop({required double zoom}) => Rect.fromCenter(
  center: const Offset(233, 233),
  width: 466 / zoom,
  height: 466 / zoom,
);

class _FacePreview extends CustomPainter {
  _FacePreview({
    required this.image,
    required this.zoom,
    required this.background,
    required this.color,
    required this.position,
    required this.bold,
  });
  final ui.Image? image;
  final double zoom;
  final Color background;
  final Color color;
  final int position;
  final bool bold;
  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 466, size.height / 466)
      ..drawColor(background, BlendMode.src);
    if (image != null) {
      canvas.drawImageRect(
        image!,
        _photoCrop(zoom: zoom),
        const Rect.fromLTWH(0, 0, 466, 466),
        Paint()..filterQuality = FilterQuality.high,
      );
    }
    for (var i = 0; i < 4; i++) {
      final painter = TextPainter(
        text: TextSpan(
          text: '1028'[i],
          style: TextStyle(
            color: color,
            fontSize: 92,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            height: 1,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout(maxWidth: 79);
      painter
        ..paint(
          canvas,
          Offset(75 + i * 79 + (79 - painter.width) / 2, position.toDouble()),
        )
        ..dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FacePreview oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.zoom != zoom ||
      oldDelegate.background != background ||
      oldDelegate.color != color ||
      oldDelegate.position != position ||
      oldDelegate.bold != bold;
}

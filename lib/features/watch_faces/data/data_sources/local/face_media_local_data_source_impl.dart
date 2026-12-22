import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/app_exception.dart';
import '../../../domain/entities/picked_face_file.dart';
import 'face_media_local_data_source.dart';

@LazySingleton(as: IFaceMediaLocalDataSource)
class FaceMediaLocalDataSourceImpl implements IFaceMediaLocalDataSource {
  const FaceMediaLocalDataSourceImpl();

  @override
  Future<PickedFaceFile?> pickFile({required int maxBytes}) async {
    final file = await FilePicker.pickFile();
    if (file == null) {
      return null;
    }
    return PickedFaceFile(
      name: file.name,
      bytes: await _read(file: file, maxBytes: maxBytes),
    );
  }

  @override
  Future<Uint8List?> pickImage({required int maxBytes}) async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) {
      return null;
    }
    return _read(file: file, maxBytes: maxBytes);
  }

  @override
  Future<Uint8List> cropToRgba({
    required Uint8List encoded,
    required int width,
    required int height,
  }) => _crop(
    encoded: encoded,
    width: width,
    height: height,
    format: ui.ImageByteFormat.rawRgba,
  );

  @override
  Future<Uint8List> cropToPng({
    required Uint8List encoded,
    required int side,
  }) => _crop(
    encoded: encoded,
    width: side,
    height: side,
    format: ui.ImageByteFormat.png,
  );

  Future<Uint8List> _crop({
    required Uint8List encoded,
    required int width,
    required int height,
    required ui.ImageByteFormat format,
  }) async {
    final ui.Image source;
    try {
      final codec = await ui.instantiateImageCodec(encoded);
      source = (await codec.getNextFrame()).image;
      codec.dispose();
    } on Exception catch (e) {
      throw ParseException(debugMessage: 'Unreadable image', cause: e);
    }
    final scale = min(source.width / width, source.height / height);
    final crop = ui.Rect.fromCenter(
      center: ui.Offset(source.width / 2, source.height / 2),
      width: width * scale,
      height: height * scale,
    );
    final target = ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..drawRect(target, ui.Paint()..color = const ui.Color(0xFF000000))
      ..drawImageRect(
        source,
        crop,
        target,
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final data = await image.toByteData(format: format);
    source.dispose();
    image.dispose();
    picture.dispose();
    if (data == null) {
      throw const ParseException(debugMessage: 'Image could not be converted');
    }
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  Future<Uint8List> _read({
    required PlatformFile file,
    required int maxBytes,
  }) async {
    const tooLarge = ValidationException(debugMessage: 'File is too large');
    if ((await file.length() ?? 0) > maxBytes) {
      throw tooLarge;
    }
    final bytes = await file.readAsBytes();
    if (bytes.length > maxBytes) {
      throw tooLarge;
    }
    return bytes;
  }
}

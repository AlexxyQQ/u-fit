import 'dart:isolate';
import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/error/guard_error_hook.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/watch_link/data/moyoung/moyoung_dial_compiler.dart';
import '../../../../core/services/watch_link/domain/entities/watch_photo_layout.dart';
import '../../../../core/services/watch_link/domain/watch_face_protocol.dart';
import '../../domain/entities/custom_face_pixels.dart';
import '../../domain/entities/picked_face_file.dart';
import '../../domain/entities/prepared_photo.dart';
import '../../domain/entities/watch_face_overview.dart';
import '../../domain/entities/watch_face_reading.dart';
import '../../domain/repositories/watch_faces_repository.dart';
import '../data_sources/local/face_media_local_data_source.dart';

@LazySingleton(as: IWatchFacesRepository)
class WatchFacesRepositoryImpl implements IWatchFacesRepository {
  const WatchFacesRepositoryImpl({
    required IWatchFaceProtocol protocol,
    required IFaceMediaLocalDataSource media,
  }) : _protocol = protocol,
       _media = media;

  static const int _maxFaceFileBytes = 8 * 1024 * 1024;
  static const int _maxImageBytes = 20 * 1024 * 1024;
  static const int _designPhotoSide = 932;

  final IWatchFaceProtocol _protocol;
  final IFaceMediaLocalDataSource _media;

  @override
  ResultFuture<WatchFaceOverview> loadOverview() => guard(() async {
    final slot = await _protocol.currentSlot();
    return WatchFaceOverview(
      currentSlot: slot,
      storage: await _optional(_protocol.storage),
      layout: await _optional(_protocol.photoLayout),
    );
  });

  @override
  Stream<Either<Failure, WatchFaceReading>> observeActiveFace() async* {
    yield await guard(
      () async => _reading(slot: await _protocol.currentSlot()),
    );
    await for (final slot in _protocol.slotChanges) {
      yield await guard(() => _reading(slot: slot));
    }
  }

  Future<WatchFaceReading> _reading({required int slot}) async =>
      WatchFaceReading(
        slot: slot,
        faceId: (await _optional(_protocol.storage))?.activeFaceId,
      );

  @override
  ResultFuture<int> selectSlot({required int slot}) => guard(() async {
    await _protocol.selectSlot(slot: slot);
    return _protocol.currentSlot();
  });

  @override
  ResultFuture<WatchPhotoLayout> setPhotoStyle({
    required WatchPhotoLayout layout,
  }) => guard(() async {
    await _protocol.setPhotoStyle(layout: layout);
    final actual = await _protocol.photoLayout();
    if (actual != layout) {
      throw const UnknownException(debugMessage: 'Watch did not confirm style');
    }
    return actual;
  });

  @override
  ResultFuture<PickedFaceFile?> pickFaceFile() =>
      guard(() => _media.pickFile(maxBytes: _maxFaceFileBytes));

  @override
  ResultFuture<PreparedPhoto?> pickPhoto({required WatchPhotoLayout layout}) =>
      guard(() async {
        final encoded = await _media.pickImage(maxBytes: _maxImageBytes);
        if (encoded == null) {
          return null;
        }
        return PreparedPhoto(
          imageRgba: await _media.cropToRgba(
            encoded: encoded,
            width: layout.width,
            height: layout.height,
          ),
          thumbRgba: await _media.cropToRgba(
            encoded: encoded,
            width: layout.thumbWidth,
            height: layout.thumbHeight,
          ),
        );
      });

  @override
  ResultFuture<Uint8List?> pickDesignPhoto() => guard(() async {
    final encoded = await _media.pickImage(maxBytes: _maxImageBytes);
    if (encoded == null) {
      return null;
    }
    return _media.cropToPng(encoded: encoded, side: _designPhotoSide);
  });

  @override
  Stream<Either<Failure, double>> uploadFaceFile({
    required PickedFaceFile file,
  }) => _results(_protocol.uploadFaceFile(bytes: file.bytes));

  @override
  Stream<Either<Failure, double>> uploadPhotoFace({
    required WatchPhotoLayout layout,
    required PreparedPhoto photo,
  }) => _results(
    _protocol.uploadPhotoFace(
      layout: layout,
      imageRgba: photo.imageRgba,
      thumbRgba: photo.thumbRgba,
    ),
  );

  @override
  Stream<Either<Failure, double>> installCustomFace({
    required Uint8List bytes,
    required int faceId,
  }) => _results(_protocol.installCustomFace(bytes: bytes, faceId: faceId));

  @override
  ResultFuture<Uint8List> compileCustomFace({
    required CustomFacePixels pixels,
  }) => guard(
    () => Isolate.run(
      () => MoyoungDialCompiler.compile(
        backgroundRgba: pixels.background,
        digitRgba: pixels.digits,
        digitWidth: pixels.digitWidth,
        digitHeight: pixels.digitHeight,
        positions: pixels.positions,
        thumbnailRgba: pixels.thumbnail,
        elements: pixels.elements,
      ),
    ),
  );

  @override
  ResultFuture<void> cancelUpload() => guard(_protocol.cancelUpload);

  Stream<Either<Failure, double>> _results(Stream<double> progress) async* {
    try {
      await for (final value in progress) {
        yield Right(value);
      }
    } on AppException catch (e) {
      yield Left(mapExceptionToFailure(e));
    } catch (e, s) {
      // A raw BLE or timeout error would otherwise leave the tab stuck sending.
      GuardErrorHook.report(e, s);
      yield const Left(Failure.unknown());
    }
  }

  Future<T?> _optional<T>(Future<T> Function() query) async {
    try {
      return await query();
    } on AppException {
      return null;
    }
  }
}

import 'dart:typed_data';
import 'package:injectable/injectable.dart';
import '../../../../core/error/typedef.dart';
import '../entities/custom_face_pixels.dart';
import '../repositories/watch_faces_repository.dart';

@lazySingleton
class CompileCustomFaceUseCase {
  const CompileCustomFaceUseCase({required IWatchFacesRepository repository})
    : _repository = repository;
  final IWatchFacesRepository _repository;
  ResultFuture<Uint8List> call({required CustomFacePixels pixels}) =>
      _repository.compileCustomFace(pixels: pixels);
}

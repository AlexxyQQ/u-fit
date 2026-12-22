import 'dart:typed_data';

import '../../../domain/entities/picked_face_file.dart';

abstract interface class IFaceMediaLocalDataSource {
  Future<PickedFaceFile?> pickFile({required int maxBytes});

  Future<Uint8List?> pickImage({required int maxBytes});

  Future<Uint8List> cropToRgba({
    required Uint8List encoded,
    required int width,
    required int height,
  });

  Future<Uint8List> cropToPng({required Uint8List encoded, required int side});
}

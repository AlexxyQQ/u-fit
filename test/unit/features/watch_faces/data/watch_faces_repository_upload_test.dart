import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ultima_companion/core/services/watch_link/domain/watch_face_protocol.dart';
import 'package:ultima_companion/features/watch_faces/data/data_sources/local/face_media_local_data_source.dart';
import 'package:ultima_companion/features/watch_faces/data/repositories/watch_faces_repository_impl.dart';
import 'package:ultima_companion/features/watch_faces/domain/entities/picked_face_file.dart';

class _Protocol extends Mock implements IWatchFaceProtocol {}

class _Media extends Mock implements IFaceMediaLocalDataSource {}

void main() {
  setUpAll(() => registerFallbackValue(Uint8List(0)));

  test('a raw error mid-upload ends the stream with a failure', () async {
    final protocol = _Protocol();
    when(
      () => protocol.uploadFaceFile(bytes: any(named: 'bytes')),
    ).thenAnswer((_) => Stream<double>.error(StateError('ble gone')));
    final repository = WatchFacesRepositoryImpl(
      protocol: protocol,
      media: _Media(),
    );

    final steps = await repository
        .uploadFaceFile(
          file: PickedFaceFile(name: 'a.bin', bytes: Uint8List(4)),
        )
        .toList();

    expect(steps, hasLength(1));
    expect(steps.single.isLeft(), isTrue);
  });
}

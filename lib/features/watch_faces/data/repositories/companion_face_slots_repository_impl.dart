import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/error/typedef.dart';
import '../../../../core/services/logger/data/app_logger.dart';
import '../../domain/entities/companion_face_slot.dart';
import '../../domain/entities/face_design.dart';
import '../../domain/repositories/companion_face_slots_repository.dart';
import '../codecs/face_design_codec.dart';

@LazySingleton(as: ICompanionFaceSlotsRepository)
class CompanionFaceSlotsRepositoryImpl
    implements ICompanionFaceSlotsRepository {
  const CompanionFaceSlotsRepositoryImpl();

  static const _maxBytes = 8 * 1024 * 1024;

  Future<Directory> _directory() async {
    final root = await getApplicationSupportDirectory();
    final directory = Directory('${root.path}/companion_face_slots');
    await directory.create(recursive: true);
    return directory;
  }

  @override
  ResultFuture<List<CompanionFaceSlot>> load() => guard(() async {
    final directory = await _directory();
    final slots = <CompanionFaceSlot>[];
    for (var slot = 1; slot <= 7; slot++) {
      final file = File('${directory.path}/$slot.json');
      if (!file.existsSync()) {
        continue;
      }
      try {
        // Avoid decoding an unexpectedly large or damaged record.
        if (await file.length() > _maxBytes * 2) {
          throw const FormatException();
        }
        final json =
            jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        final bytes = base64Decode(json['bytes'] as String);
        final id = json['faceId'] as int;
        if (bytes.isEmpty ||
            bytes.length > _maxBytes ||
            id <= 0 ||
            id > 0x7fffffff) {
          throw const FormatException();
        }
        FaceDesign? design;
        final encodedDesign = json['design'];
        if (encodedDesign != null) {
          try {
            design = FaceDesignCodec.decode(
              json: encodedDesign as Map<String, dynamic>,
            );
          } on Object catch (error) {
            AppLogger.warning(
              'Ignoring damaged face design in slot $slot: $error',
              name: 'CompanionFaceSlotsRepository',
            );
          }
        }
        slots.add(
          CompanionFaceSlot(
            slot: slot,
            name: json['name'] as String,
            bytes: bytes,
            faceId: id,
            design: design,
          ),
        );
      } on Object {
        AppLogger.warning(
          'Ignoring damaged companion face slot $slot',
          name: 'CompanionFaceSlotsRepository',
        );
      }
    }
    return slots;
  });

  @override
  ResultFuture<void> save({
    required int slot,
    required String name,
    required Uint8List bytes,
    required int faceId,
  }) => _write(slot: slot, name: name, bytes: bytes, faceId: faceId);

  @override
  ResultFuture<void> saveDesign({
    required int slot,
    required FaceDesign design,
    required Uint8List bytes,
    required int faceId,
  }) => _write(
    slot: slot,
    name: design.name,
    bytes: bytes,
    faceId: faceId,
    design: design,
  );

  ResultFuture<void> _write({
    required int slot,
    required String name,
    required Uint8List bytes,
    required int faceId,
    FaceDesign? design,
  }) => guard(() async {
    if (slot < 1 ||
        slot > 7 ||
        bytes.isEmpty ||
        bytes.length > _maxBytes ||
        faceId <= 0 ||
        faceId > 0x7fffffff) {
      throw ArgumentError('Invalid companion face slot');
    }
    final directory = await _directory();
    final file = File('${directory.path}/$slot.json');
    final record = jsonEncode({
      'name': name,
      'bytes': base64Encode(bytes),
      'faceId': faceId,
      if (design != null) 'design': FaceDesignCodec.encode(design: design),
    });
    // Load drops records this big, so refuse to write one that would vanish.
    if (record.length > _maxBytes * 2) {
      throw ArgumentError('Companion face slot is too large');
    }
    final tempDirectory = await directory.createTemp('slot-$slot-');
    try {
      final temp = File('${tempDirectory.path}/slot.json');
      await temp.writeAsString(record, flush: true);
      await temp.rename(file.path);
    } finally {
      await tempDirectory.delete(recursive: true);
    }
  });

  @override
  ResultFuture<void> delete({required int slot}) => guard(() async {
    if (slot < 1 || slot > 7) {
      throw ArgumentError('Invalid companion face slot');
    }
    final directory = await _directory();
    final file = File('${directory.path}/$slot.json');
    if (file.existsSync()) {
      await file.delete();
    }
  });
}

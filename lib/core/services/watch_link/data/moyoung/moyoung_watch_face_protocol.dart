import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:injectable/injectable.dart';

import '../../../../error/app_exception.dart';
import '../../domain/entities/watch_face_storage.dart';
import '../../domain/entities/watch_photo_layout.dart';
import '../../domain/watch_face_protocol.dart';
import 'moyoung_commands.dart';
import 'moyoung_file_transfer.dart';
import 'moyoung_frame.dart';
import 'moyoung_rgb565.dart';
import 'moyoung_session.dart';

@LazySingleton(as: IWatchFaceProtocol)
class MoYoungWatchFaceProtocol implements IWatchFaceProtocol {
  MoYoungWatchFaceProtocol({
    required MoYoungSession session,
    @ignoreParam Duration settle = MoYoungFileTransfer.defaultSettle,
  }) : _session = session,
       _settle = settle;

  static const int minimumFileBytes = 16;
  static const int _layoutBaseLength = 37;
  static const int _layoutSizedLength = 46;
  static const int _storageQuery = 0x10;
  static const int _activateMarketFace = 0x11;
  static const int _e500Template = 88;
  static const int _e500DownloadedSlot = 7;

  final MoYoungSession _session;
  final Duration _settle;
  MoYoungFileTransfer? _transfer;
  bool _isUploading = false;
  int? _uploadGeneration;
  bool _isCancelRequested = false;

  @override
  Stream<int> get slotChanges => _session.frames
      .where(
        (f) => f.command == MoYoungCommands.currentFace && f.payload.isNotEmpty,
      )
      .map((f) => f.payload.first);

  @override
  Future<int> currentSlot() async {
    final reply = await _query(
      command: MoYoungCommands.currentFace,
      matches: (f) =>
          f.command == MoYoungCommands.currentFace && f.payload.isNotEmpty,
    );
    return reply.payload.first;
  }

  @override
  Future<void> selectSlot({required int slot}) async {
    if (slot < 1 || slot > _e500DownloadedSlot) {
      throw ValidationException(debugMessage: 'Slot $slot is out of range');
    }
    _session.requireReady();
    if (slot == _e500DownloadedSlot) {
      final activeId = (await storage()).activeFaceId;
      if (activeId <= 0) {
        throw const ValidationException(
          debugMessage: 'No downloaded face installed',
        );
      }
      await _session.send(
        command: MoYoungCommands.watchFace,
        payload: [
          _activateMarketFace,
          ...MoYoungCommands.u32le(value: activeId),
        ],
      );
    }
    await _sendSlot(slot: slot);
  }

  Future<void> _sendSlot({required int slot}) =>
      _session.send(command: MoYoungCommands.selectFace, payload: [slot]);

  @override
  Future<WatchFaceStorage> storage() async {
    final reply = await _query(
      command: MoYoungCommands.watchFace,
      payload: const [_storageQuery],
      matches: (f) =>
          f.isReply(
            to: MoYoungCommands.watchFace,
            prefix: const [_storageQuery],
          ) &&
          f.payload.length >= 9,
    );
    return WatchFaceStorage(
      activeFaceId: MoYoungCommands.readU32le(bytes: reply.payload, offset: 1),
      maxBytes: MoYoungCommands.readU32le(bytes: reply.payload, offset: 5),
      templateIds: List.unmodifiable(reply.payload.skip(9)),
    );
  }

  @override
  Future<WatchPhotoLayout> photoLayout() async {
    final reply = await _query(
      command: MoYoungCommands.photoLayout,
      matches: (f) =>
          f.command == MoYoungCommands.photoLayout &&
          f.payload.length >= _layoutBaseLength,
    );
    return parseLayout(payload: reply.payload);
  }

  @override
  Future<void> setPhotoStyle({required WatchPhotoLayout layout}) async {
    _session.requireReady();
    await _session.send(
      command: MoYoungCommands.setPhotoLayout,
      payload: layoutPayload(layout: layout, pictureMd5: layout.pictureMd5),
    );
  }

  static WatchPhotoLayout parseLayout({required List<int> payload}) {
    if (payload.length != _layoutSizedLength) {
      throw ParseException(
        debugMessage: 'Unsupported layout reply of ${payload.length} bytes',
      );
    }
    int u16(int offset) =>
        MoYoungCommands.readU16be(bytes: payload, offset: offset);
    return WatchPhotoLayout(
      timePosition: payload[0],
      topContent: payload[1],
      bottomContent: payload[2],
      textColor: u16(3),
      pictureMd5: ascii.decode(payload.sublist(5, 37), allowInvalid: true),
      width: u16(37),
      thumbWidth: u16(39),
      height: u16(41),
      thumbHeight: u16(43),
      compression: payload[45],
    );
  }

  static List<int> layoutPayload({
    required WatchPhotoLayout layout,
    required String pictureMd5,
  }) => [
    layout.timePosition,
    layout.topContent,
    layout.bottomContent,
    layout.textColor >> 8,
    layout.textColor & 0xff,
    ...ascii.encode(pictureMd5),
  ];

  @override
  Stream<double> uploadFaceFile({required Uint8List bytes}) => _exclusive(
    run: () async* {
      final available = await storage();
      yield* _uploadMarketFile(bytes: bytes, limit: available.maxBytes);
    },
  );

  @override
  Stream<double> installCustomFace({
    required Uint8List bytes,
    required int faceId,
  }) => _exclusive(
    run: () async* {
      if (faceId <= 0 || faceId > 0x7fffffff) {
        throw const ValidationException(debugMessage: 'Invalid custom face ID');
      }
      final available = await storage();
      if (!available.templateIds.contains(_e500Template)) {
        throw const ValidationException(
          debugMessage: 'E500 face template unavailable',
        );
      }
      if (bytes.length < minimumFileBytes ||
          ByteData.sublistView(bytes).getUint32(0) != 0x2300ffff) {
        throw const ValidationException(
          debugMessage: 'Invalid custom face package',
        );
      }
      await for (final progress in _uploadMarketFile(
        bytes: bytes,
        limit: available.maxBytes,
      )) {
        yield progress * 0.95;
      }
      _requireNotCancelled();
      await _session.send(
        command: MoYoungCommands.watchFace,
        payload: [
          _activateMarketFace,
          ...MoYoungCommands.u32le(value: faceId),
        ],
      );
      _requireNotCancelled();
      await _sendSlot(slot: _e500DownloadedSlot);
      final confirmedId = (await storage()).activeFaceId;
      final confirmedSlot = await currentSlot();
      _requireNotCancelled();
      if (confirmedId != faceId || confirmedSlot != _e500DownloadedSlot) {
        throw const ParseException(
          debugMessage: 'Watch did not confirm the custom face',
        );
      }
      yield 1;
    },
  );

  Stream<double> _uploadMarketFile({
    required Uint8List bytes,
    required int limit,
  }) async* {
    _requireNotCancelled();
    if (bytes.length < minimumFileBytes || bytes.length > limit) {
      throw ValidationException(
        debugMessage: 'File of ${bytes.length} bytes, limit $limit',
      );
    }
    final reply = await _query(
      command: MoYoungCommands.deviceInfo,
      payload: const [1],
      matches: (f) =>
          f.isReply(to: MoYoungCommands.deviceInfo, prefix: const [1]) &&
          f.payload.length >= 3,
    );
    final blockLength = MoYoungCommands.readU16le(
      bytes: reply.payload,
      offset: 1,
    );
    if (blockLength == 0) {
      throw const ParseException(debugMessage: 'Watch gave no block length');
    }
    yield* _run(
      command: MoYoungCommands.faceTransfer,
      data: bytes,
      blockLength: blockLength,
    );
  }

  @override
  Stream<double> uploadPhotoFace({
    required WatchPhotoLayout layout,
    required Uint8List imageRgba,
    required Uint8List thumbRgba,
  }) => _exclusive(
    run: () async* {
      _session.requireReady();
      if (!layout.isSupported ||
          imageRgba.length != layout.width * layout.height * 4 ||
          thumbRgba.length != layout.thumbWidth * layout.thumbHeight * 4) {
        throw const ValidationException(
          debugMessage: 'Photo does not match the watch layout',
        );
      }
      final data = Uint8List.fromList([
        ...MoYoungRgb565.fromRgba(rgba: imageRgba),
        ...MoYoungRgb565.fromRgba(rgba: thumbRgba),
      ]);
      await _session.send(
        command: MoYoungCommands.setPhotoLayout,
        payload: layoutPayload(
          layout: layout,
          pictureMd5: md5.convert(data).toString(),
        ),
      );
      yield* _run(
        command: MoYoungCommands.photoTransfer,
        data: data,
        blockLength: _session.chunkSize,
      );
    },
  );

  @override
  Future<void> cancelUpload() async {
    _isCancelRequested = true;
    await _transfer?.cancel();
  }

  Stream<double> _run({
    required int command,
    required Uint8List data,
    required int blockLength,
  }) async* {
    _requireNotCancelled();
    final transfer = MoYoungFileTransfer(
      session: _session,
      command: command,
      data: data,
      blockLength: blockLength,
      settle: _settle,
    );
    _transfer = transfer;
    try {
      yield* transfer.progress;
    } finally {
      _transfer = null;
    }
  }

  Stream<double> _exclusive({required Stream<double> Function() run}) async* {
    if (_isUploading) {
      throw const UnknownException(debugMessage: 'An upload is in progress');
    }
    _isUploading = true;
    _isCancelRequested = false;
    _uploadGeneration = _session.connectionGeneration;
    try {
      yield* run();
    } finally {
      _isUploading = false;
    }
  }

  void _requireNotCancelled() {
    if (_isCancelRequested) {
      throw const RequestCancelledException(debugMessage: 'Upload cancelled');
    }
    if (_session.connectionGeneration != _uploadGeneration) {
      throw const UnknownException(debugMessage: 'Watch connection changed');
    }
  }

  Future<MoYoungFrame> _query({
    required int command,
    required bool Function(MoYoungFrame frame) matches,
    List<int> payload = const [],
  }) async {
    _session.requireReady();
    return _session.request(
      command: command,
      payload: payload,
      matches: matches,
    );
  }
}

import 'moyoung_frame.dart';
import 'moyoung_frame_codec.dart';

class MoYoungFrameDecoder {
  final List<int> _buffer = [];
  int _expected = 0;

  MoYoungFrame? feed({required List<int> bytes}) {
    if (_expected == 0) {
      _expected = MoYoungFrameCodec.declaredLength(bytes: bytes);
      if (_expected == 0) {
        return null;
      }
    }
    _buffer.addAll(bytes);
    if (_buffer.length < _expected) {
      return null;
    }
    final frame = _buffer.length == _expected
        ? MoYoungFrame(
            command: _buffer[4],
            payload: List.unmodifiable(
              _buffer.sublist(MoYoungFrameCodec.headerLength),
            ),
          )
        : null;
    reset();
    return frame;
  }

  void reset() {
    _buffer.clear();
    _expected = 0;
  }
}

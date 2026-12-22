import 'dart:convert';

abstract final class CustomFaceDraftCodec {
  static List<Map<String, dynamic>> decode({required String source}) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is! List) {
        return [];
      }
      return decoded.whereType<Map<String, dynamic>>().where((draft) {
        final background = draft['background'];
        final color = draft['color'];
        final position = draft['position'];
        return background is int &&
            background >= 0 &&
            background < 8 &&
            color is int &&
            color >= 0 &&
            color < 8 &&
            position is int &&
            position >= 0 &&
            position < 3 &&
            draft['bold'] is bool &&
            (draft['photo'] == null || draft['photo'] is String);
      }).toList();
    } on FormatException {
      return [];
    }
  }
}

import 'dart:convert';

abstract final class MoYoungText {
  static const String unknownCaller = 'Unknown';
  static const int callLimit = 38;
  static const int fallbackLimit = 92;
  static const int titleLimit = 64;
  static const String _ellipsis = '…';

  static const String _emojiPattern =
      r'(?:[\u{1F1E6}-\u{1F1FF}]{2}|\p{Extended_Pictographic}'
      r'(?:\u{FE0F}|\u{200D}\p{Extended_Pictographic}|[\u{1F3FB}-\u{1F3FF}])*)';

  static final RegExp _emoji = RegExp(_emojiPattern, unicode: true);

  static String sanitize({required String text}) => text
      .replaceAll(RegExp('[\u{2005}\u{2006}]'), ' ')
      .replaceAll('\u{1F4F9}', '[Video Camera]')
      .replaceAll(_emoji, '[emoji]');

  static String compose({
    required String appName,
    required String title,
    required String body,
  }) {
    final head = title.trim();
    final text = body.trim();
    if (text.isEmpty) {
      return head;
    }
    if (head.isEmpty ||
        head == appName ||
        head == 'WhatsApp' ||
        text.startsWith(head)) {
      return text;
    }
    return '$head:$text';
  }

  static String cutUtf8({required String text, required int maxBytes}) {
    final result = StringBuffer();
    var used = 0;
    for (final rune in text.runes) {
      final character = String.fromCharCode(rune);
      final length = utf8.encode(character).length;
      if (used + length > maxBytes) {
        break;
      }
      result.write(character);
      used += length;
    }
    return result.toString();
  }

  static String cap({required String text, required int limit}) {
    final colon = text.indexOf(':');
    final titled = colon > 0
        ? cutUtf8(text: text.substring(0, colon), maxBytes: titleLimit) +
              text.substring(colon)
        : text;
    if (utf8.encode(titled).length <= limit) {
      return titled;
    }
    return '${cutUtf8(text: titled, maxBytes: limit)}$_ellipsis';
  }

  static int messageLimit({required int watchMaxLength}) =>
      watchMaxLength > 10 ? watchMaxLength - 10 : fallbackLimit;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/watch_faces/presentation/bloc/custom_face_draft_codec.dart';

void main() {
  test('ignores malformed drafts and preserves valid entries', () {
    final drafts = CustomFaceDraftCodec.decode(
      source:
          '[{"background":1,"color":0,"position":1,"bold":true,"photo":null},{"background":99,"color":0,"position":1,"bold":true},null]',
    );
    expect(drafts, hasLength(1));
    expect(drafts.single['background'], 1);
  });

  test('returns an empty collection for corrupt JSON', () {
    expect(CustomFaceDraftCodec.decode(source: '{'), isEmpty);
  });
}

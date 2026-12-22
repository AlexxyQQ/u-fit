import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/moyoung_face_package_parser.dart';

void main() {
  const ids = [24565, 31957, 30587, 30516, 29614, 29582];
  final directory = Directory('../re-notes/samples/store');
  final hasSamples = directory.existsSync();

  for (final id in ids) {
    test(
      'parses catalog package $id and accounts for every byte',
      () {
        final data = File('${directory.path}/$id.bin').readAsBytesSync();
        final package = MoYoungFacePackage.parse(Uint8List.fromList(data));
        final offsets = {
          if (package.hasLeadingPixel)
            package.metadataEnd: (
              offset: package.metadataEnd,
              width: 1,
              height: 1,
            ),
          for (final image in package.allImages) image.offset: image,
        };
        final sorted = offsets.keys.toList()..sort();
        expect(sorted.first, package.metadataEnd);
        var end = package.metadataEnd;
        for (final offset in sorted) {
          expect(offset, end);
          end = package.decode(offsets[offset]!).end;
          end += (4 - end % 4) % 4;
          expect(
            data.sublist(package.decode(offsets[offset]!).end, end),
            everyElement(0xff),
          );
        }
        expect(data.length, end);
      },
      skip: hasSamples ? false : 'reference packages are not available',
    );
  }

  test(
    '24565 record layouts',
    () {
      final package = MoYoungFacePackage.parse(
        File('${directory.path}/24565.bin').readAsBytesSync(),
      );
      expect(package.fonts, hasLength(2));
      final hands = package.recordsOf(0x0a);
      expect(hands.map((r) => r.selector), [0, 1, 2]);
      expect(hands.map((r) => r.points.last.x), [233, 233, 233]);
      expect(hands.map((r) => r.images.single.height), [154, 202, 299]);
      expect(package.recordsOf(0x00).single.images.single.width, 37);
      expect(package.recordsOf(0x06).single.option, 2);
      expect(package.recordsOf(0x07).single.points.single.x, 234);
      expect(package.recordsOf(0x0e).single.images, hasLength(12));
      expect(package.recordsOf(0x23).single.images.single.width, 15);
    },
    skip: hasSamples ? false : 'reference packages are not available',
  );

  test(
    '29614 distance record carries the decimal point at +32',
    () {
      final package = MoYoungFacePackage.parse(
        File('${directory.path}/29614.bin').readAsBytesSync(),
      );
      final point = package.recordsOf(0x08).single.images.single;
      expect([point.width, point.height], [8, 22]);
      expect(package.recordsOf(0x12).map((r) => r.selector), [6, 0, 2]);
      expect(package.recordsOf(0x12).map((r) => r.count), [11, 11, 11]);
    },
    skip: hasSamples ? false : 'reference packages are not available',
  );
}

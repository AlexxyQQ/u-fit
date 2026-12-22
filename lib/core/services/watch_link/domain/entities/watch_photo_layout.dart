import 'package:equatable/equatable.dart';

class WatchPhotoLayout extends Equatable {
  const WatchPhotoLayout({
    required this.timePosition,
    required this.topContent,
    required this.bottomContent,
    required this.textColor,
    required this.pictureMd5,
    required this.width,
    required this.height,
    required this.thumbWidth,
    required this.thumbHeight,
    required this.compression,
  });

  static const int uncompressed = 0xff;

  final int timePosition;
  final int topContent;
  final int bottomContent;
  final int textColor;
  final String pictureMd5;
  final int width;
  final int height;
  final int thumbWidth;
  final int thumbHeight;
  final int compression;

  WatchPhotoLayout copyWith({
    int? timePosition,
    int? topContent,
    int? bottomContent,
    int? textColor,
  }) => WatchPhotoLayout(
    timePosition: timePosition ?? this.timePosition,
    topContent: topContent ?? this.topContent,
    bottomContent: bottomContent ?? this.bottomContent,
    textColor: textColor ?? this.textColor,
    pictureMd5: pictureMd5,
    width: width,
    height: height,
    thumbWidth: thumbWidth,
    thumbHeight: thumbHeight,
    compression: compression,
  );

  bool get isSupported =>
      compression == uncompressed &&
      width > 0 &&
      height > 0 &&
      width <= 1024 &&
      height <= 1024 &&
      thumbWidth > 0 &&
      thumbHeight > 0 &&
      thumbWidth <= width &&
      thumbHeight <= height;

  @override
  List<Object?> get props => [
    timePosition,
    topContent,
    bottomContent,
    textColor,
    pictureMd5,
    width,
    height,
    thumbWidth,
    thumbHeight,
    compression,
  ];
}

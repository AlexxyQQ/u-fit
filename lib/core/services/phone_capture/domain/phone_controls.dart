import '../../watch_link/domain/enums/watch_media_key.dart';

/// Things the watch can ask the phone to do.
abstract interface class IPhoneControls {
  Future<void> pressMediaKey({required WatchMediaKey key});

  /// Copies the picture at [path] into the phone's gallery.
  Future<void> savePhoto({required String path});
}

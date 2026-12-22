import 'package:injectable/injectable.dart';

import '../domain/entities/watch_gatt_config.dart';
import '../domain/watch_session.dart';
import 'moyoung/moyoung_session.dart';
import 'watch_gatt_constants.dart';

@module
abstract class WatchLinkModule {
  @lazySingleton
  WatchGattConfig get gattConfig => WatchGattConstants.config;

  @lazySingleton
  IWatchSession session(MoYoungSession session) => session;
}

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../domain/platform_capabilities.dart';

@LazySingleton(as: IPlatformCapabilities)
class PlatformCapabilitiesImpl implements IPlatformCapabilities {
  const PlatformCapabilitiesImpl();

  @override
  bool get canForwardPhoneEvents =>
      defaultTargetPlatform == TargetPlatform.android;
}

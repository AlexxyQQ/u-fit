import '../../../domain/entities/forwarding_settings.dart';

abstract interface class IForwardingSettingsLocalDataSource {
  ForwardingSettings read();

  Future<void> write({required ForwardingSettings settings});
}

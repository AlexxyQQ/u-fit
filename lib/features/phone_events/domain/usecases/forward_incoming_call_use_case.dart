import 'package:injectable/injectable.dart';

import '../../../../core/services/phone_capture/domain/entities/phone_call.dart';
import '../entities/phone_event_entry.dart';
import '../enums/delivery_status.dart';
import '../enums/phone_event_kind.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class ForwardIncomingCallUseCase {
  const ForwardIncomingCallUseCase({required IPhoneEventsRepository repository})
    : _repository = repository;

  final IPhoneEventsRepository _repository;

  Future<PhoneEventEntry> call({required PhoneCall incoming}) async {
    final number = incoming.number ?? '';
    final name = incoming.contactName ?? number;
    var delivery = DeliveryStatus.skipped;
    if (_repository.readSettings().forwardCalls &&
        _repository.isWatchConnected) {
      final result = await _repository.showIncomingCall(
        name: name,
        number: number,
      );
      delivery = result.isRight()
          ? DeliveryStatus.forwarded
          : DeliveryStatus.failed;
    }
    return PhoneEventEntry(
      kind: PhoneEventKind.call,
      title: name,
      body: number,
      at: incoming.at,
      delivery: delivery,
    );
  }
}

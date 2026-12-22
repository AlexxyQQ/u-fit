import 'package:injectable/injectable.dart';

import '../../../../core/services/phone_capture/domain/entities/phone_call.dart';
import '../entities/phone_event_entry.dart';
import '../enums/delivery_status.dart';
import '../enums/phone_event_kind.dart';
import '../repositories/phone_events_repository.dart';

@lazySingleton
class ForwardMissedCallUseCase {
  const ForwardMissedCallUseCase({required IPhoneEventsRepository repository})
    : _repository = repository;

  final IPhoneEventsRepository _repository;

  Future<PhoneEventEntry> call({required PhoneCall missed}) async {
    final number = missed.number ?? '';
    final caller = missed.contactName ?? number;
    var delivery = DeliveryStatus.skipped;
    if (caller.isNotEmpty &&
        _repository.readSettings().forwardCalls &&
        _repository.isWatchConnected) {
      final result = await _repository.sendMissedCall(caller: caller);
      delivery = result.isRight()
          ? DeliveryStatus.forwarded
          : DeliveryStatus.failed;
    }
    return PhoneEventEntry(
      kind: PhoneEventKind.missedCall,
      title: caller,
      body: number,
      at: missed.at,
      delivery: delivery,
    );
  }
}

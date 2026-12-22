import 'package:equatable/equatable.dart';

class WatchGattRef extends Equatable {
  const WatchGattRef({
    required this.serviceUuid,
    required this.characteristicUuid,
  });

  final String serviceUuid;
  final String characteristicUuid;

  @override
  List<Object?> get props => [serviceUuid, characteristicUuid];
}

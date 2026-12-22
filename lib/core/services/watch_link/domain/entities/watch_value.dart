import 'package:equatable/equatable.dart';

import '../enums/watch_characteristic.dart';

class WatchValue extends Equatable {
  const WatchValue({required this.characteristic, required this.bytes});

  final WatchCharacteristic characteristic;
  final List<int> bytes;

  @override
  List<Object?> get props => [characteristic, bytes];
}

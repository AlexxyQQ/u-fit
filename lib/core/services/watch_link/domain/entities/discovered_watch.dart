import 'package:equatable/equatable.dart';

class DiscoveredWatch extends Equatable {
  const DiscoveredWatch({
    required this.id,
    required this.name,
    required this.rssi,
    this.isCompatible = false,
    this.isBonded = false,
  });

  final String id;
  final String name;
  final int rssi;
  final bool isCompatible;
  final bool isBonded;

  @override
  List<Object?> get props => [id, name, rssi, isCompatible, isBonded];
}

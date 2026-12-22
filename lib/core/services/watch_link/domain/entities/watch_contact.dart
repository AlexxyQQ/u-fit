import 'package:equatable/equatable.dart';

class WatchContact extends Equatable {
  const WatchContact({
    required this.id,
    required this.name,
    required this.number,
  });

  static const int maxCount = 8;

  final int id;
  final String name;
  final String number;

  @override
  List<Object?> get props => [id, name, number];
}

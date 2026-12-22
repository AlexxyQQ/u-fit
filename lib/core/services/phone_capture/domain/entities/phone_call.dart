import 'package:equatable/equatable.dart';

import '../enums/call_state.dart';

class PhoneCall extends Equatable {
  const PhoneCall({
    required this.state,
    required this.at,
    this.number,
    this.contactName,
  });

  final CallState state;
  final DateTime at;
  final String? number;
  final String? contactName;

  @override
  List<Object?> get props => [state, at, number, contactName];
}

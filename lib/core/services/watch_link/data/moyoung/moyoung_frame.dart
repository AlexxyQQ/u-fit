import 'package:equatable/equatable.dart';

class MoYoungFrame extends Equatable {
  const MoYoungFrame({required this.command, required this.payload});

  final int command;
  final List<int> payload;

  bool isReply({required int to, List<int> prefix = const []}) {
    if (command != to || payload.length < prefix.length) {
      return false;
    }
    for (var i = 0; i < prefix.length; i++) {
      if (payload[i] != prefix[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  List<Object?> get props => [command, payload];
}

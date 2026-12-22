import 'package:equatable/equatable.dart';

class StravaCredentials extends Equatable {
  const StravaCredentials({required this.clientId, required this.clientSecret});

  final String clientId;
  final String clientSecret;

  bool get isValid =>
      clientId.trim().isNotEmpty && clientSecret.trim().isNotEmpty;

  @override
  List<Object?> get props => [clientId, clientSecret];
}

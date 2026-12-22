import 'package:equatable/equatable.dart';

class StravaAuthRequest extends Equatable {
  const StravaAuthRequest({
    required this.authorizeUrl,
    required this.redirectUri,
    required this.clientId,
    required this.clientSecret,
  });

  final String authorizeUrl;
  final String redirectUri;
  final String clientId;
  final String clientSecret;

  @override
  List<Object?> get props => [
    authorizeUrl,
    redirectUri,
    clientId,
    clientSecret,
  ];
}

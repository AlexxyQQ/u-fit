import 'package:equatable/equatable.dart';

import '../enums/connected_app_kind.dart';

class ConnectAppParams extends Equatable {
  const ConnectAppParams({
    required this.kind,
    this.authorizationCode,
    this.clientId,
    this.clientSecret,
  });

  final ConnectedAppKind kind;
  final String? authorizationCode;
  final String? clientId;
  final String? clientSecret;

  @override
  List<Object?> get props => [kind, authorizationCode, clientId, clientSecret];
}

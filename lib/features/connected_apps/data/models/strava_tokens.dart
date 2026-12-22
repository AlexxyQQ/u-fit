import 'package:equatable/equatable.dart';

class StravaTokens extends Equatable {
  const StravaTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    this.athleteName,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final String? athleteName;

  bool isExpired({required DateTime now}) =>
      !expiresAt.isAfter(now.add(const Duration(minutes: 2)));

  @override
  List<Object?> get props => [
    accessToken,
    refreshToken,
    expiresAt,
    athleteName,
  ];
}

import 'package:equatable/equatable.dart';

class CapturedNotification extends Equatable {
  const CapturedNotification({
    required this.packageName,
    required this.appName,
    required this.title,
    required this.text,
    required this.postedAt,
    this.isSmsApp = false,
  });

  final String packageName;
  final String appName;
  final String title;
  final String text;
  final DateTime postedAt;
  final bool isSmsApp;

  @override
  List<Object?> get props => [
    packageName,
    appName,
    title,
    text,
    postedAt,
    isSmsApp,
  ];
}

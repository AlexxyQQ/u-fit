import 'package:flutter/material.dart';

class AppPopupDialog extends StatelessWidget {
  const AppPopupDialog({
    required this.content,
    this.title,
    this.actions = const [],
    super.key,
  });

  final String? title;

  final Widget content;

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: title == null ? null : Text(title!),
      scrollable: true,
      content: content,
      actions: actions.isEmpty ? null : actions,
    );
  }
}

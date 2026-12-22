import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/permission/domain/enums/app_permission.dart';
import 'package:ultima_companion/features/permission/presentation/enums/permission_content.dart';

void main() {
  late Map<String, dynamic> translations;

  setUpAll(() {
    final json = File('assets/translations/en-GB.json').readAsStringSync();
    translations = jsonDecode(json) as Map<String, dynamic>;
  });

  Object? lookup(String key) {
    Object? node = translations;
    for (final part in key.split('.')) {
      node = node is Map<String, dynamic> ? node[part] : null;
    }
    return node;
  }

  test('every permission has its four texts in the translations', () {
    for (final permission in AppPermission.values) {
      for (final key in [
        permission.titleKey,
        permission.messageKey,
        permission.reAskTitleKey,
        permission.reAskMessageKey,
      ]) {
        expect(lookup(key), isA<String>(), reason: 'missing key $key');
      }
    }
  });

  test('keys are semantic, not file paths', () {
    expect(AppPermission.camera.titleKey, 'features.permission.camera.title');
    expect(
      AppPermission.activityRecognition.reAskMessageKey,
      'features.permission.activityRecognition.reAskMessage',
    );
  });
}

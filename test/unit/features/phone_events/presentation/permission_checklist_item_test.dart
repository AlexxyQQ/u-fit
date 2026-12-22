import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ultima_companion/features/phone_events/presentation/enums/permission_checklist_item.dart';

void main() {
  test('Android keeps every checklist item', () {
    expect(PermissionChecklistItem.available, PermissionChecklistItem.values);
  });

  test('iOS drops the items it can never grant', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    expect(PermissionChecklistItem.available, [
      PermissionChecklistItem.bluetooth,
      PermissionChecklistItem.location,
      PermissionChecklistItem.contacts,
      PermissionChecklistItem.notifications,
    ]);
  });
}

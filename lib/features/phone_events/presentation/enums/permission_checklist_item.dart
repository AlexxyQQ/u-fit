import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../config/constants/gen/locale_keys.g.dart';
import '../../../permission/domain/enums/app_permission.dart';
import '../../../permission/presentation/bloc/permission_bloc.dart';

enum PermissionChecklistItem {
  bluetooth(permission: AppPermission.bluetooth, icon: Icons.bluetooth),
  location(
    permission: AppPermission.location,
    icon: Icons.location_on_outlined,
  ),
  notificationAccess(
    permission: null,
    icon: Icons.notifications_active_outlined,
  ),
  phone(permission: AppPermission.phone, icon: Icons.phone_outlined),
  contacts(permission: AppPermission.contacts, icon: Icons.contacts_outlined),
  notifications(
    permission: AppPermission.notification,
    icon: Icons.notifications_outlined,
  );

  const PermissionChecklistItem({required this.permission, required this.icon});

  final AppPermission? permission;
  final IconData icon;

  // iOS has no call log or other-app notification access, so a request there can never succeed.
  bool get androidOnly => this == notificationAccess || this == phone;

  static List<PermissionChecklistItem> get available => [
    for (final item in values)
      if (defaultTargetPlatform == TargetPlatform.android || !item.androidOnly)
        item,
  ];

  bool isGranted({
    required PermissionState permissions,
    required bool hasNotificationAccess,
  }) {
    final required = permission;
    return required == null
        ? hasNotificationAccess
        : permissions.isGranted(required);
  }

  String get title => switch (this) {
    bluetooth => LocaleKeys.features_phoneEvents_permissions_bluetooth_title,
    location => LocaleKeys.features_phoneEvents_permissions_location_title,
    notificationAccess =>
      LocaleKeys.features_phoneEvents_permissions_notificationAccess_title,
    phone => LocaleKeys.features_phoneEvents_permissions_phone_title,
    contacts => LocaleKeys.features_phoneEvents_permissions_contacts_title,
    notifications =>
      LocaleKeys.features_phoneEvents_permissions_notifications_title,
  }.tr();

  String get hint => switch (this) {
    bluetooth => LocaleKeys.features_onboarding_permissions_hints_bluetooth,
    location => LocaleKeys.features_onboarding_permissions_hints_location,
    notificationAccess =>
      LocaleKeys.features_onboarding_permissions_hints_notificationAccess,
    phone => LocaleKeys.features_onboarding_permissions_hints_phone,
    contacts => LocaleKeys.features_onboarding_permissions_hints_contacts,
    notifications =>
      LocaleKeys.features_onboarding_permissions_hints_notifications,
  }.tr();

  String get message => switch (this) {
    bluetooth => LocaleKeys.features_phoneEvents_permissions_bluetooth_message,
    location => LocaleKeys.features_phoneEvents_permissions_location_message,
    notificationAccess =>
      LocaleKeys.features_phoneEvents_permissions_notificationAccess_message,
    phone => LocaleKeys.features_phoneEvents_permissions_phone_message,
    contacts => LocaleKeys.features_phoneEvents_permissions_contacts_message,
    notifications =>
      LocaleKeys.features_phoneEvents_permissions_notifications_message,
  }.tr();
}

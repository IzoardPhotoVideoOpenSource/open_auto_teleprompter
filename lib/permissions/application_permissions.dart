import 'dart:io';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Android readiness policy. Grants are always read from the OS.
class ApplicationPermissions {
  const ApplicationPermissions();

  static bool get appliesOnCurrentPlatform => Platform.isAndroid;

  Future<Map<Permission, PermissionStatus>> read() async {
    final capabilities = await const MethodChannel(
      'com.izoardphoto.openautoteleprompter/overlay',
    ).invokeMapMethod<String, bool>('capabilities');

    // A failed capability query must not silently bypass a required grant.
    if (capabilities == null ||
        !capabilities.containsKey('overlay') ||
        !capabilities.containsKey('notificationRuntime')) {
      throw StateError('Android permission capabilities unavailable.');
    }

    final requiredPermissions = [
      Permission.microphone,
      if (capabilities['overlay'] == true) Permission.systemAlertWindow,
      if (capabilities['notificationRuntime'] == true) Permission.notification,
    ];

    return {
      for (final permission in requiredPermissions)
        permission: await permission.status,
    };
  }

  static bool allGranted(Map<Permission, PermissionStatus> statuses) =>
      statuses.isNotEmpty &&
      statuses.values.every((status) => status.isGranted);

  Future<PermissionStatus> request(Permission permission) =>
      permission.request();

  Future<void> openSettings() async {
    if (!await openAppSettings()) {
      throw StateError('Unable to open application settings.');
    }
  }
}

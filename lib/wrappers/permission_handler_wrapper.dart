// @internal makes the analyzer warn when an app calls a method directly. It's
// only meant for files in lib/src, hence the ignore.
// ignore_for_file: invalid_internal_annotation

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionHandlerWrapper {
  static var _instance = PermissionHandlerWrapper._();

  static PermissionHandlerWrapper get get => _instance;

  @visibleForTesting
  static void set(PermissionHandlerWrapper manager) => _instance = manager;

  @visibleForTesting
  static void reset() => _instance = PermissionHandlerWrapper._();

  PermissionHandlerWrapper._();

  Future<bool> requestLocation() async =>
      (await Permission.location.request()).isGranted;

  Future<bool> get isLocationGranted async => Permission.location.isGranted;

  Future<bool> requestLocationAlways() async =>
      (await Permission.locationAlways.request()).isGranted;

  Future<bool> get isLocationAlwaysGranted async =>
      Permission.locationAlways.isGranted;

  /// Don't call directly. Call `PermissionsManager.requestPhotos()` instead.
  @internal
  Future<bool> requestAccessMediaLocation() async =>
      (await Permission.accessMediaLocation.request()).isGranted;

  Future<bool> requestStorage() async =>
      (await Permission.storage.request()).isGranted;

  /// Don't call directly. Call `PermissionsManager.requestPhotos()` instead.
  @internal
  Future<bool> requestPhotos() async =>
      (await Permission.photos.request()).isGranted;

  /// Observed behaviour:
  ///   - On an iOS fresh install, returns [PermissionStatus.denied]
  ///     immediately if Podfile isn't updated. See
  ///     https://github.com/Baseflow/flutter-permission-handler/issues/1497#issuecomment-3361080105
  ///     for details.
  ///   - User selects "Don't Allow", returns
  ///     [PermissionStatus.permanentlyDenied].
  ///   - User selects "Allow", returns [PermissionStatus.granted].
  /// Don't call directly. Call
  /// `PermissionsManager.requestNotification()` instead.
  @internal
  Future<bool> requestNotification() async =>
      (await _notification.request()).isGranted;

  Future<bool> get isNotificationDenied => _notification.isDenied;

  Future<bool> get isNotificationGranted => _notification.isGranted;

  Permission get _notification => Permission.notification;

  Future<bool> openSettings() => openAppSettings();
}

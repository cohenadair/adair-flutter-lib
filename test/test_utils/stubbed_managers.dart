import 'package:adair_flutter_lib/adair_flutter_lib.dart';
import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/managers/app_review_manager.dart';
import 'package:adair_flutter_lib/managers/auth_manager.dart';
import 'package:adair_flutter_lib/managers/contact_info_manager.dart';
import 'package:adair_flutter_lib/managers/email_manager.dart';
import 'package:adair_flutter_lib/managers/permissions_manager.dart';
import 'package:adair_flutter_lib/managers/properties_manager.dart';
import 'package:adair_flutter_lib/managers/subscription_manager.dart';
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/app_check_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/connection_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/crashlytics_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/device_info_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/file_picker_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/firebase_auth_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/firebase_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/firestore_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/functions_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/http_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/in_app_review_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/io_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/local_notifications_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/method_channel_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/native_time_zone_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/package_info_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/path_provider_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/permission_handler_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/purchases_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/share_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/shared_preferences_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/storage_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/url_launcher_wrapper.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:quiver/strings.dart';
import 'package:timezone/data/latest_all.dart';
import 'package:timezone/timezone.dart';

import '../mocks/mocks.mocks.dart';

class StubbedManagers {
  late final MockAdairFlutterLib adairFlutterLib;
  late final MockAdairFlutterLibAppConfig appConfig;
  late final MockAppReviewManager appReviewManager;
  late final MockAuthManager authManager;
  late final MockContactInfoManager contactInfoManager;
  late final MockEmailManager emailManager;
  late final MockPermissionsManager permissionsManager;
  late final MockPropertiesManager propertiesManager;
  late final MockSubscriptionManager subscriptionManager;
  late final MockTimeManager timeManager;

  late final MockFirebaseWrapper firebaseWrapper;
  late final MockAppCheckWrapper appCheckWrapper;
  late final MockAnalyticsWrapper analyticsWrapper;
  late final MockConnectionWrapper connectionWrapper;
  late final MockCrashlyticsWrapper crashlyticsWrapper;
  late final MockDeviceInfoWrapper deviceInfoWrapper;
  late final MockFilePickerWrapper filePickerWrapper;
  late final MockFirebaseAuthWrapper firebaseAuthWrapper;
  late final MockFirestoreWrapper firestoreWrapper;
  late final MockFunctionsWrapper functionsWrapper;
  late final MockHttpWrapper httpWrapper;
  late final MockShareWrapper shareWrapper;
  late final MockInAppReviewWrapper inAppReviewWrapper;
  late final MockIoWrapper ioWrapper;
  late final MockLocalNotificationsWrapper localNotificationsWrapper;
  late final MockMethodChannelWrapper methodChannelWrapper;
  late final MockNativeTimeZoneWrapper nativeTimeZoneWrapper;
  late final MockPackageInfoWrapper packageInfoWrapper;
  late final MockPermissionHandlerWrapper permissionHandlerWrapper;
  late final MockPurchasesWrapper purchasesWrapper;
  late final MockPathProviderWrapper pathProviderWrapper;
  late final MockSharedPreferencesWrapper sharedPreferencesWrapper;
  late final MockStorageWrapper storageWrapper;
  late final MockUrlLauncherWrapper urlLauncherWrapper;

  // TODO: Remove the Future return type.
  static Future<StubbedManagers> create() async {
    return StubbedManagers._();
  }

  StubbedManagers._() {
    adairFlutterLib = MockAdairFlutterLib();
    when(adairFlutterLib.init()).thenAnswer((_) => Future.value());
    AdairFlutterLib.set(adairFlutterLib);

    appConfig = MockAdairFlutterLibAppConfig();
    when(appConfig.colorAppTheme).thenReturn(Colors.pink);
    when(appConfig.colorAppBarContent).thenReturn((_) => Colors.white);
    when(appConfig.signInLogo).thenReturn("assets/sign_in_logo.svg");
    when(appConfig.landingLogo).thenReturn("assets/landing_logo.svg");
    when(appConfig.proLogo).thenReturn("assets/pro_logo.svg");
    when(appConfig.appName).thenReturn("Test App");
    when(appConfig.companyName).thenReturn("Test, Inc.");
    when(appConfig.themeMode).thenReturn(() => ThemeMode.system);
    when(appConfig.logPrefix).thenReturn("AL");
    AdairFlutterLibAppConfig.set(appConfig);

    propertiesManager = MockPropertiesManager();
    when(propertiesManager.init()).thenAnswer((_) => Future.value());
    when(propertiesManager.stringForKey(any)).thenReturn("");
    PropertiesManager.set(propertiesManager);

    subscriptionManager = MockSubscriptionManager();
    when(subscriptionManager.init()).thenAnswer((_) => Future.value());
    SubscriptionManager.set(subscriptionManager);

    appReviewManager = MockAppReviewManager();
    when(appReviewManager.init()).thenAnswer((_) => Future.value());
    AppReviewManager.set(appReviewManager);

    authManager = MockAuthManager();
    when(authManager.signOut()).thenAnswer((_) async {});
    when(
      authManager.signIn(
        email: anyNamed("email"),
        password: anyNamed("password"),
        verification: anyNamed("verification"),
      ),
    ).thenAnswer((_) async => null);
    when(authManager.verifyCurrentUser(any)).thenAnswer((_) async => null);
    AuthManager.set(authManager);

    contactInfoManager = MockContactInfoManager();
    when(contactInfoManager.init()).thenAnswer((_) => Future.value());
    when(contactInfoManager.setName(any)).thenAnswer((_) => Future.value());
    when(contactInfoManager.setEmail(any)).thenAnswer((_) => Future.value());
    when(
      contactInfoManager.migrate(
        name: anyNamed("name"),
        email: anyNamed("email"),
      ),
    ).thenAnswer((_) => Future.value());
    when(contactInfoManager.name).thenReturn(null);
    when(contactInfoManager.email).thenReturn(null);
    ContactInfoManager.set(contactInfoManager);

    emailManager = MockEmailManager();
    EmailManager.set(emailManager);

    permissionsManager = MockPermissionsManager();
    PermissionsManager.set(permissionsManager);

    firebaseWrapper = MockFirebaseWrapper();
    FirebaseWrapper.set(firebaseWrapper);

    appCheckWrapper = MockAppCheckWrapper();
    AppCheckWrapper.set(appCheckWrapper);

    analyticsWrapper = MockAnalyticsWrapper();
    AnalyticsWrapper.set(analyticsWrapper);

    connectionWrapper = MockConnectionWrapper();
    when(
      connectionWrapper.hasInternetAccess(uris: anyNamed("uris")),
    ).thenAnswer((_) async => true);
    ConnectionWrapper.set(connectionWrapper);

    crashlyticsWrapper = MockCrashlyticsWrapper();
    CrashlyticsWrapper.set(crashlyticsWrapper);

    ioWrapper = MockIoWrapper();
    IoWrapper.set(ioWrapper);

    nativeTimeZoneWrapper = MockNativeTimeZoneWrapper();
    NativeTimeZoneWrapper.set(nativeTimeZoneWrapper);

    packageInfoWrapper = MockPackageInfoWrapper();
    PackageInfoWrapper.set(packageInfoWrapper);

    purchasesWrapper = MockPurchasesWrapper();
    PurchasesWrapper.set(purchasesWrapper);

    inAppReviewWrapper = MockInAppReviewWrapper();
    InAppReviewWrapper.set(inAppReviewWrapper);

    sharedPreferencesWrapper = MockSharedPreferencesWrapper();
    SharedPreferencesWrapper.set(sharedPreferencesWrapper);

    timeManager = MockTimeManager();
    stubCurrentTime(DateTime.now());
    TimeManager.set(timeManager);

    deviceInfoWrapper = MockDeviceInfoWrapper();
    DeviceInfoWrapper.set(deviceInfoWrapper);

    filePickerWrapper = MockFilePickerWrapper();
    FilePickerWrapper.set(filePickerWrapper);

    firebaseAuthWrapper = MockFirebaseAuthWrapper();
    FirebaseAuthWrapper.set(firebaseAuthWrapper);

    firestoreWrapper = MockFirestoreWrapper();
    FirestoreWrapper.set(firestoreWrapper);

    functionsWrapper = MockFunctionsWrapper();
    FunctionsWrapper.set(functionsWrapper);

    httpWrapper = MockHttpWrapper();
    HttpWrapper.set(httpWrapper);

    shareWrapper = MockShareWrapper();
    ShareWrapper.set(shareWrapper);

    localNotificationsWrapper = MockLocalNotificationsWrapper();
    LocalNotificationsWrapper.set(localNotificationsWrapper);

    methodChannelWrapper = MockMethodChannelWrapper();
    MethodChannelWrapper.set(methodChannelWrapper);
    // Default: return a real (inert) MethodChannel for whatever name is
    // requested, echoing it back for fidelity. Stubbed here rather than
    // left to each downstream test, since any manager that constructs a
    // MethodChannel via this wrapper as part of its own construction (e.g.
    // a field initializer) would otherwise throw MissingStubError in every
    // widget test that builds it, whether or not that test cares about
    // platform channels at all.
    when(
      methodChannelWrapper.channel(any),
    ).thenAnswer((i) => MethodChannel(i.positionalArguments.first as String));

    permissionHandlerWrapper = MockPermissionHandlerWrapper();
    PermissionHandlerWrapper.set(permissionHandlerWrapper);

    pathProviderWrapper = MockPathProviderWrapper();
    PathProviderWrapper.set(pathProviderWrapper);

    storageWrapper = MockStorageWrapper();
    StorageWrapper.set(storageWrapper);

    urlLauncherWrapper = MockUrlLauncherWrapper();
    UrlLauncherWrapper.set(urlLauncherWrapper);
  }

  void stubCurrentTime(DateTime now, {String timeZone = "America/New_York"}) {
    initializeTimeZones();

    final defaultLocation = getLocation(timeZone);
    final tzNow = TZDateTime.from(now, defaultLocation);
    when(timeManager.now(any)).thenReturn(tzNow);
    when(timeManager.currentDateTime).thenReturn(tzNow);
    when(timeManager.currentTime).thenReturn(TimeOfDay.fromDateTime(tzNow));
    when(timeManager.currentTimestamp).thenReturn(tzNow.millisecondsSinceEpoch);

    when(
      timeManager.currentLocation,
    ).thenReturn(TimeZoneLocation.fromName(timeZone));
    when(timeManager.currentTimeZone).thenReturn(timeZone);
    when(timeManager.dateTime(any, any)).thenAnswer((invocation) {
      String? tz = invocation.positionalArguments.length == 2
          ? invocation.positionalArguments[1]
          : null;
      if (isEmpty(tz)) {
        tz = timeZone;
      }
      return TZDateTime.fromMillisecondsSinceEpoch(
        getLocation(tz!),
        invocation.positionalArguments[0],
      );
    });
    when(timeManager.dateTimeToTz(any)).thenAnswer(
      (invocation) => TZDateTime.from(
        invocation.positionalArguments.first,
        defaultLocation,
      ),
    );
    when(
      timeManager.dateTimeFromValues(any, any, any, any, any, any, any, any),
    ).thenAnswer(
      (invocation) => TZDateTime(
        defaultLocation,
        invocation.positionalArguments[0],
        invocation.positionalArguments[1],
        invocation.positionalArguments[2],
        invocation.positionalArguments[3],
        invocation.positionalArguments[4],
        invocation.positionalArguments[5],
        invocation.positionalArguments[6],
        invocation.positionalArguments[7],
      ),
    );

    when(
      nativeTimeZoneWrapper.getAvailableTimeZones(),
    ).thenAnswer((_) => Future.value([timeManager.currentTimeZone]));
    when(
      nativeTimeZoneWrapper.getLocalTimeZone(),
    ).thenAnswer((_) => Future.value(timeManager.currentTimeZone));
  }

  void stubIosDeviceInfo({
    String? iosVersion = "17.0.0",
    String? machine = "iPhone Name",
  }) {
    when(ioWrapper.isIOS).thenReturn(true);
    when(ioWrapper.isAndroid).thenReturn(false);

    when(deviceInfoWrapper.iosInfo).thenAnswer(
      (_) => Future.value(
        IosDeviceInfo.fromMap({
          "freeDiskSize": 0,
          "totalDiskSize": 0,
          "physicalRamSize": 0,
          "availableRamSize": 0,
          "name": "iOS Device Info",
          "systemName": "iOS System",
          "systemVersion": iosVersion,
          "model": "iPhone",
          "modelName": "14 Pro",
          "localizedModel": "iPhone",
          "identifierForVendor": "Vendor ID",
          "isPhysicalDevice": true,
          "isiOSAppOnMac": false,
          "utsname": {
            "sysname": "Sys name",
            "nodename": "Node name",
            "release": "Release",
            "version": "Version",
            "machine": machine,
          },
        }),
      ),
    );
  }

  void stubAndroidDeviceInfo({int sdkInt = 33}) {
    when(ioWrapper.isIOS).thenReturn(false);
    when(ioWrapper.isAndroid).thenReturn(true);

    final buildVersion = MockAndroidBuildVersion();
    when(buildVersion.sdkInt).thenReturn(sdkInt);

    final deviceInfo = MockAndroidDeviceInfo();
    when(deviceInfo.version).thenReturn(buildVersion);
    when(deviceInfo.model).thenReturn("Pixel XL");
    when(deviceInfo.id).thenReturn("ABCD1234");

    when(
      deviceInfoWrapper.androidInfo,
    ).thenAnswer((_) => Future.value(deviceInfo));
  }
}

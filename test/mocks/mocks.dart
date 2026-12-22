import 'package:adair_flutter_lib/adair_flutter_lib.dart';
import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/managers/app_review_manager.dart';
import 'package:adair_flutter_lib/managers/auth_manager.dart';
import 'package:adair_flutter_lib/managers/contact_info_manager.dart';
import 'package:adair_flutter_lib/managers/email_manager.dart';
import 'package:adair_flutter_lib/managers/manager.dart';
import 'package:adair_flutter_lib/managers/permissions_manager.dart';
import 'package:adair_flutter_lib/managers/properties_manager.dart';
import 'package:adair_flutter_lib/managers/subscription_manager.dart';
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/utils/log.dart';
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
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mockito/annotations.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

@GenerateMocks([AdairFlutterLib])
@GenerateMocks([AnalyticsWrapper])
@GenerateMocks([AppCheckWrapper])
@GenerateMocks([AdairFlutterLibAppConfig])
@GenerateMocks([AppReviewManager])
@GenerateMocks([AuthManager])
@GenerateMocks([ConnectionWrapper])
@GenerateMocks([ContactInfoManager])
@GenerateMocks([CrashlyticsWrapper])
@GenerateMocks([CustomerInfo])
@GenerateMocks([DeviceInfoWrapper])
@GenerateMocks([EmailManager])
@GenerateMocks([EntitlementInfo])
@GenerateMocks([EntitlementInfos])
@GenerateMocks([FlutterLocalNotificationsPlugin])
@GenerateMocks([InAppReviewWrapper])
@GenerateMocks([IoWrapper])
@GenerateMocks([IntroductoryPrice])
@GenerateMocks([LocalNotificationsWrapper])
@GenerateMocks(
  [],
  customMocks: [
    MockSpec<Log>(unsupportedMembers: {Symbol("sync"), Symbol("async")}),
  ],
)
@GenerateMocks([LogInResult])
@GenerateMocks([Manager])
@GenerateMocks([MethodChannel])
@GenerateMocks([MethodChannelWrapper])
@GenerateMocks([NativeTimeZoneWrapper])
@GenerateMocks([PackageInfoWrapper])
@GenerateMocks([PathProviderWrapper])
@GenerateMocks([Offering])
@GenerateMocks([Offerings])
@GenerateMocks([Package])
@GenerateMocks([PermissionHandlerWrapper])
@GenerateMocks([PermissionsManager])
@GenerateMocks([PlatformException])
@GenerateMocks([PropertiesManager])
@GenerateMocks([PurchasesWrapper])
@GenerateMocks([SharedPreferencesAsync])
@GenerateMocks([SharedPreferencesWrapper])
@GenerateMocks([StoreProduct])
@GenerateMocks([SubscriptionManager])
@GenerateMocks([TimeManager])
@GenerateMocks([TimeZoneLocation])
@GenerateMocks([UrlLauncherWrapper])
@GenerateMocks([AndroidBuildVersion])
@GenerateMocks([AndroidDeviceInfo])
@GenerateMocks([IosDeviceInfo])
@GenerateMocks([FilePickerWrapper])
@GenerateMocks([StorageWrapper])
@GenerateMocks([FirebaseAuthWrapper])
@GenerateMocks([IdTokenResult])
@GenerateMocks([FirebaseWrapper])
@GenerateMocks([FirestoreWrapper])
@GenerateMocks([FunctionsWrapper])
@GenerateMocks([HttpWrapper])
@GenerateMocks([ShareWrapper])
@GenerateMocks([HttpsCallable])
@GenerateMocks([TaskSnapshot])
@GenerateMocks([UploadTask])
@GenerateMocks([User])
@GenerateMocks([UserCredential])
@GenerateMocks(
  [],
  customMocks: [
    MockSpec<DocumentSnapshot<Map<String, dynamic>>>(as: #MockDocumentSnapshot),
    MockSpec<CollectionReference<Map<String, dynamic>>>(
      as: #MockCollectionReference,
    ),
    MockSpec<DocumentReference<Map<String, dynamic>>>(
      as: #MockDocumentReference,
    ),
    MockSpec<QuerySnapshot<Map<String, dynamic>>>(as: #MockQuerySnapshot),
    MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(
      as: #MockQueryDocumentSnapshot,
    ),
    MockSpec<DocumentChange<Map<String, dynamic>>>(as: #MockDocumentChange),
    MockSpec<WriteBatch>(as: #MockWriteBatch),
  ],
)
void main() {}

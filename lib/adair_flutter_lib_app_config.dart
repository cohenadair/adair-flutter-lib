import 'package:material_ui/material_ui.dart';

class AdairFlutterLibAppConfig {
  static var _instance = AdairFlutterLibAppConfig._();

  static AdairFlutterLibAppConfig get get => _instance;

  @visibleForTesting
  static void set(AdairFlutterLibAppConfig manager) => _instance = manager;

  @visibleForTesting
  static void reset() => _instance = AdairFlutterLibAppConfig._();

  AdairFlutterLibAppConfig._();

  late final String appName;
  late final String? companyName;

  // Per-context logo asset paths (SVGs), rendered via TintedSvgPicture. Null
  // when an app has no use for that context (e.g. pro-iq has no pro page).
  // Exposed as asserting getters below rather than directly, so a call site
  // that reaches a context the app never configured fails fast with a clear
  // message instead of a bare null-check-operator crash.
  late final String? _signInLogo;
  late final String? _landingLogo;
  late final String? _proLogo;

  late final String? _appStoreId;

  // TODO: All theme-related properties should be handled in the app's theme.
  //  Remove them from here.
  @Deprecated(
    "Use BuildContext.colorApp instead, and set theme colors using AdairFlutterLibThemeExtension.",
  )
  late final MaterialColor colorAppTheme;

  // TODO: Equivalent to onApp. Should be deprecated.
  late final Color Function(bool) colorAppBarContent;
  late final ThemeMode Function() themeMode;

  /// Identifies the app in log messages. Has a default because logging can
  /// happen before, or without, [init], such as in a background isolate.
  var logPrefix = "AL";

  /// Needs to be called while initializing the main Flutter app, likely in
  /// initState.
  void init({
    required String appName,
    String? companyName,
    String? signInLogo,
    String? landingLogo,
    String? proLogo,
    String? appStoreId,
    MaterialColor? colorAppTheme,
    Color Function(bool)? colorAppBarContent,
    ThemeMode Function()? themeMode,
    String logPrefix = "AL",
  }) {
    this.appName = appName;
    this.logPrefix = logPrefix;
    this.companyName = companyName;
    _signInLogo = signInLogo;
    _landingLogo = landingLogo;
    _proLogo = proLogo;
    _appStoreId = appStoreId;
    this.colorAppTheme = colorAppTheme ?? Colors.pink;
    this.colorAppBarContent = colorAppBarContent ?? (_) => Colors.white;
    this.themeMode = themeMode ?? () => ThemeMode.system;
  }

  String get signInLogo {
    assert(_signInLogo != null, "signInLogo was not provided to init()");
    return _signInLogo!;
  }

  String get landingLogo {
    assert(_landingLogo != null, "landingLogo was not provided to init()");
    return _landingLogo!;
  }

  String get proLogo {
    assert(_proLogo != null, "proLogo was not provided to init()");
    return _proLogo!;
  }

  /// The number in the app's App Store URL, without the "id" prefix. Needed by
  /// apps that link to their store listing.
  String get appStoreId {
    assert(_appStoreId != null, "appStoreId was not provided to init()");
    return _appStoreId!;
  }
}

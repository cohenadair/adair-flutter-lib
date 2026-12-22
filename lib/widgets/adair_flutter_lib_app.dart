import 'package:adair_flutter_lib/managers/auth_manager.dart';
import 'package:adair_flutter_lib/managers/manager.dart';
import 'package:adair_flutter_lib/pages/landing_page.dart';
import 'package:adair_flutter_lib/widgets/async_builder.dart';
import 'package:adair_flutter_lib/widgets/plain_splash_screen.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../adair_flutter_lib_app_config.dart';
import '../l10n/gen/adair_flutter_lib_localizations.dart';
import '../pages/sign_in_page.dart';
import '../utils/root.dart';
import '../utils/widget.dart';

class AdairFlutterLibApp extends StatefulWidget {
  /// A list of managers that need to be initialized before the app starts.
  /// While these managers initialize, a loading page is shown before either
  /// the [SignInPage] or [homeBuilder]. [AuthManager.signOut] also calls
  /// each manager's [Manager.onSignOut], in this order.
  final List<Manager> managers;

  /// Extra work to do before the app starts, run after all [managers] are
  /// initialized. Errors are handled the same as those thrown by [managers].
  final Future<void> Function()? onInit;

  /// True if errors thrown while the app initializes are logged as fatal.
  final bool isInitErrorFatal;

  /// Shown while the app initializes. Defaults to [PlainSplashScreen].
  final WidgetBuilder? loadingBuilder;

  /// Shown if the app fails to initialize. Defaults to [LandingPage].
  final WidgetBuilder? errorBuilder;

  /// True if the system's status and navigation bars are shown once the app
  /// has initialized, for apps that hide them while launching.
  final bool showsSystemUiAfterInit;

  /// Non-null if user authentication using Firebase is required; null
  /// otherwise.
  final SignInPageInfo? signInPageInfo;

  /// See [MaterialApp.theme].
  final ThemeData? theme;

  /// See [MaterialApp.darkTheme].
  final ThemeData? darkTheme;

  /// See [MaterialApp.themeMode].
  final ThemeMode? themeMode;

  /// The home page of the app. If [requiresAuth] is true, this page is rendered
  /// only if the user is signed in.
  final WidgetBuilder homeBuilder;

  /// See [MaterialApp.localizationsDelegates]. [AdairFlutterLibLocalizations]
  /// and [GlobalMaterialLocalizations.delegates] (Material, Cupertino, and
  /// widgets localizations) are included automatically.
  final Iterable<LocalizationsDelegate> localizationsDelegates;

  /// See [MaterialApp.supportedLocales]. Defaults to US and Canadian English.
  final Iterable<Locale> supportedLocales;

  /// See [MaterialApp.locale].
  final Locale? locale;

  const AdairFlutterLibApp({
    this.managers = const [],
    this.onInit,
    this.isInitErrorFatal = false,
    this.loadingBuilder,
    this.errorBuilder,
    this.showsSystemUiAfterInit = true,
    this.signInPageInfo,
    this.theme,
    this.darkTheme,
    this.themeMode,
    required this.homeBuilder,
    this.localizationsDelegates = const [],
    this.supportedLocales = const [Locale("en", "US"), Locale("en", "CA")],
    this.locale,
  });

  @override
  State<AdairFlutterLibApp> createState() => _AdairFlutterLibAppState();
}

class _AdairFlutterLibAppState extends State<AdairFlutterLibApp> {
  late final Future<void> _initAppFuture;

  @override
  void initState() {
    super.initState();

    _initAppFuture = _initApp();
    if (!widget.showsSystemUiAfterInit) {
      return;
    }

    _initAppFuture
        .whenComplete(
          () => WidgetsBinding.instance.addPostFrameCallback((_) {
            SystemChrome.setEnabledSystemUIMode(
              SystemUiMode.manual,
              overlays: SystemUiOverlay.values,
            );
          }),
        )
        .ignore();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) {
        Root.get.buildContext = context;
        return AdairFlutterLibAppConfig.get.appName;
      },
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      themeMode: widget.themeMode,
      builder: materialUiCompatibilityBuilder,
      home: Stack(
        children: [
          AsyncBuilder.future(
            future: _initAppFuture,
            errorReason: "Initializing app",
            isErrorFatal: widget.isInitErrorFatal,
            loadingBuilder:
                widget.loadingBuilder ?? (_) => const PlainSplashScreen(),
            errorBuilder:
                widget.errorBuilder ?? (_) => LandingPage(hasError: true),
            builder: (context, _) => _buildStartPage(context),
          ),
        ],
      ),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        AdairFlutterLibLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        ...widget.localizationsDelegates,
      ],
      supportedLocales: widget.supportedLocales,
      locale: widget.locale,
    );
  }

  Widget _buildStartPage(BuildContext context) {
    return widget.signInPageInfo == null
        ? widget.homeBuilder(context)
        : SignInPage(
            info: widget.signInPageInfo!,
            homeBuilder: widget.homeBuilder,
          );
  }

  Future<void> _initApp() async {
    AuthManager.get.managers = widget.managers;
    for (var manager in widget.managers) {
      await manager.init();
    }
    await widget.onInit?.call();
  }
}

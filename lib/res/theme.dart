import 'package:adair_flutter_lib/res/style.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../adair_flutter_lib_app_config.dart';

// TODO: https://github.com/cohenadair/anglers-log/issues/920
//  There's not a ton of commonality here, and _elevatedButtonTheme
//  doesn't work for Material 3. Should revert to Flutter defaults wherever
//  possible (i.e. remove most of what's in this file in favour of proper
//  Flutter theming + extensions (if needed).

// TODO: All color variables should fetch from a custom theme
//  (see BuildContexts.colorApp).

const useMaterial3 = false;

class AdairFlutterLibTheme {
  /// Matches the Material 3 default, which is smaller than Material 2's.
  static const _displaySmallFontSize = 36.0;

  static ThemeData light() =>
      _withTextTheme(ThemeData.light(useMaterial3: useMaterial3)).copyWith(
        primaryColor: AdairFlutterLibAppConfig.get.colorAppTheme,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: AdairFlutterLibAppConfig.get.colorAppTheme,
        ).copyWith(error: Colors.red),
        elevatedButtonTheme: _elevatedButtonTheme(),
      );

  static ThemeData dark() =>
      _withTextTheme(ThemeData.dark(useMaterial3: useMaterial3)).copyWith(
        primaryColor: AdairFlutterLibAppConfig.get.colorAppTheme,
        colorScheme: ThemeData.dark(
          useMaterial3: useMaterial3,
        ).colorScheme.copyWith(error: Colors.red),
        elevatedButtonTheme: _elevatedButtonTheme(),
      );

  static ThemeData _withTextTheme(ThemeData theme) => theme.copyWith(
    textTheme: theme.textTheme.copyWith(
      displaySmall: theme.textTheme.displaySmall?.copyWith(
        fontSize: _displaySmallFontSize,
      ),
    ),
  );

  static ElevatedButtonThemeData _elevatedButtonTheme() =>
      ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty<Color>.fromMap({
            WidgetState.any: AdairFlutterLibAppConfig.get.colorAppTheme,
          }),
        ),
      );
}

/// Should be used for an app's theme colors, not default styles or dimensions.
/// The latter should be declared in the [BuildContexts] extension.
@immutable
class AdairFlutterLibThemeExtension
    extends ThemeExtension<AdairFlutterLibThemeExtension> {
  /// The app's main theme color.
  final Color? app;

  /// The primary (full emphasis) color of widgets rendered on top of [app].
  final Color? onApp;

  /// The secondary (less emphasis) color of widgets rendered on top of [app].
  final Color? onAppSecondary;

  /// The disabled color of widgets rendered on top of [app].
  final Color? onAppDisabled;

  /// The app's success color (e.g. success snack bars).
  final Color? success;

  /// The primary color of widgets rendered on top of [success].
  final Color? onSuccess;

  /// The background color of dialogs and popup panels (e.g.
  /// [DropdownOptionsView]). Falls back to
  /// `Theme.of(context).colorScheme.surfaceContainerHighest` when unset.
  final Color? popupBackground;

  // TODO: Move to BuildContext extension below.
  /// The radius of the top-left of a NavigationRail content widget, as shown
  /// in https://m3.material.io/components/navigation-rail/overview.
  final double navigationRailContentRadius;

  const AdairFlutterLibThemeExtension({
    this.app,
    this.onApp,
    this.onAppSecondary,
    this.onAppDisabled,
    this.success,
    this.onSuccess,
    this.popupBackground,
    this.navigationRailContentRadius = 36.0,
  });

  @override
  ThemeExtension<AdairFlutterLibThemeExtension> copyWith({
    Color? app,
    Color? onApp,
    Color? onAppSecondary,
    Color? onAppDisabled,
    Color? success,
    Color? onSuccess,
    Color? popupBackground,
  }) {
    return AdairFlutterLibThemeExtension(
      app: app ?? this.app,
      onApp: onApp ?? this.onApp,
      onAppSecondary: onAppSecondary ?? this.onAppSecondary,
      onAppDisabled: onAppDisabled ?? this.onAppDisabled,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      popupBackground: popupBackground ?? this.popupBackground,
    );
  }

  @override
  ThemeExtension<AdairFlutterLibThemeExtension> lerp(
    covariant ThemeExtension<AdairFlutterLibThemeExtension>? other,
    double t,
  ) {
    if (other is! AdairFlutterLibThemeExtension) {
      return this;
    }
    return AdairFlutterLibThemeExtension(
      app: Color.lerp(app, other.app, t),
      onApp: Color.lerp(onApp, other.onApp, t),
      onAppSecondary: Color.lerp(onAppSecondary, other.onAppSecondary, t),
      onAppDisabled: Color.lerp(onAppDisabled, other.onAppDisabled, t),
      success: Color.lerp(success, other.success, t),
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t),
      popupBackground: Color.lerp(popupBackground, other.popupBackground, t),
    );
  }
}

extension BuildContexts on BuildContext {
  // TODO: Can be replaced with
  //  `bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;`
  bool get isDarkTheme {
    switch (AdairFlutterLibAppConfig.get.themeMode()) {
      case ThemeMode.system:
        return MediaQuery.of(this).platformBrightness == Brightness.dark;
      case ThemeMode.light:
        return false;
      case ThemeMode.dark:
        return true;
    }
  }

  /// The default style for body text. The weight is set explicitly because
  /// `titleMedium` is bolder in Material 3 than it is in Material 2.
  TextStyle get stylePrimary => Theme.of(
    this,
  ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.normal);

  TextStyle get styleSecondary => stylePrimary.copyWith(color: Colors.grey);

  TextStyle get styleDisabled =>
      stylePrimary.copyWith(color: Theme.of(this).disabledColor);

  TextStyle get styleError => stylePrimary.copyWith(color: colorError);

  TextStyle get styleWarning => stylePrimary.copyWith(color: Colors.orange);

  TextStyle get styleSuccess => stylePrimary.copyWith(color: colorSuccess);

  TextStyle get styleHyperlink => stylePrimary.copyWith(
    color: Colors.blue,
    decoration: TextDecoration.underline,
  );

  TextStyle get styleSubtext =>
      Theme.of(this).textTheme.bodySmall!.copyWith(color: stylePrimary.color);

  TextStyle get styleSecondarySubtext =>
      styleSubtext.copyWith(color: styleSecondary.color);

  TextStyle get styleListHeading =>
      Theme.of(this).textTheme.bodyLarge!.copyWith(color: colorApp);

  TextStyle get styleTitle1 => Theme.of(this).textTheme.displaySmall!.copyWith(
    color: stylePrimary.color,
    fontWeight: fontWeightBold,
  );

  TextStyle get styleTitle2 =>
      Theme.of(this).textTheme.headlineSmall!.copyWith(color: colorText);

  TextStyle get styleOnApp => stylePrimary.copyWith(color: colorOnApp);

  TextStyle get styleOnAppSecondary =>
      stylePrimary.copyWith(color: colorOnAppSecondary);

  TextStyle? get styleTitleLargeBold => Theme.of(
    this,
  ).textTheme.titleLarge?.copyWith(fontWeight: fontWeightBoldTitle);

  TextStyle? get styleLabelMediumSecondary =>
      Theme.of(this).textTheme.labelMedium?.copyWith(color: colorSecondaryText);

  Color get colorError => Theme.of(this).colorScheme.error;

  Color get colorSuccess =>
      Theme.of(this).extension<AdairFlutterLibThemeExtension>()?.success ??
      Colors.green;

  Color get colorOnSuccess =>
      Theme.of(this).extension<AdairFlutterLibThemeExtension>()?.onSuccess ??
      Colors.white;

  Color get colorApp =>
      Theme.of(this).extension<AdairFlutterLibThemeExtension>()?.app ??
      Colors.pink;

  Color get colorOnApp =>
      Theme.of(this).extension<AdairFlutterLibThemeExtension>()?.onApp ??
      Colors.white;

  Color get colorOnAppSecondary =>
      Theme.of(
        this,
      ).extension<AdairFlutterLibThemeExtension>()?.onAppSecondary ??
      Colors.white54;

  Color get colorOnAppDisabled =>
      Theme.of(
        this,
      ).extension<AdairFlutterLibThemeExtension>()?.onAppDisabled ??
      Colors.white38;

  Color get colorText => isDarkTheme ? Colors.white : Colors.black;

  /// The app's `Card` background color, for widgets that need to visually
  /// match a [Card] without being one (e.g. placeholders, Hero transition
  /// scrims).
  Color get colorCard =>
      Theme.of(this).cardTheme.color ?? Theme.of(this).colorScheme.surface;

  /// The background color of dialogs and popup panels (e.g.
  /// [DropdownOptionsView]). See
  /// [AdairFlutterLibThemeExtension.popupBackground].
  Color get colorPopupBackground =>
      Theme.of(
        this,
      ).extension<AdairFlutterLibThemeExtension>()?.popupBackground ??
      Theme.of(this).colorScheme.surfaceContainerHighest;

  Color get colorBarChartLines => isDarkTheme ? Colors.white12 : Colors.black12;

  Color get colorBoxShadow => isDarkTheme ? Colors.black54 : Colors.grey;

  Color get colorSecondaryText => isDarkTheme ? Colors.white54 : Colors.black54;

  Color get colorTertiaryText => isDarkTheme ? Colors.white30 : Colors.black38;

  Color get colorGreyAccent => isDarkTheme ? Colors.white38 : Colors.black45;

  Color get colorGreyAccentLight =>
      isDarkTheme ? Colors.grey.shade800 : Colors.grey.shade200;

  double get radiusNavigationRailContent =>
      Theme.of(this)
          .extension<AdairFlutterLibThemeExtension>()
          ?.navigationRailContentRadius ??
      0;

  TextStyle? get styleAppBarTitle =>
      (Theme.of(this).appBarTheme.titleTextStyle ??
              Theme.of(this).textTheme.titleLarge)
          ?.copyWith(color: colorOnAppBar);

  Color get colorOnAppBar =>
      isDarkTheme ? Theme.of(this).colorScheme.onSurface : colorOnApp;

  Color get colorOnAppBarDisabled =>
      isDarkTheme ? Colors.white38 : colorOnAppDisabled;

  SystemUiOverlayStyle get appBarSystemStyle =>
      isDarkTheme ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  /// [appBarSystemStyle] without the Android navigation bar fields, for pages
  /// with no app bar, whose [AnnotatedRegion] also covers the bottom of the
  /// screen.
  SystemUiOverlayStyle get statusBarStyle => SystemUiOverlayStyle(
    statusBarBrightness: appBarSystemStyle.statusBarBrightness,
    statusBarIconBrightness: appBarSystemStyle.statusBarIconBrightness,
  );
}

import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/res/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils/testable.dart';

void main() {
  setUp(() {
    AdairFlutterLibAppConfig.reset();
  });

  testWidgets("colorTertiaryText is white30 in dark mode", (tester) async {
    AdairFlutterLibAppConfig.get.init(
      appName: "Test App",
      themeMode: () => ThemeMode.dark,
    );
    var context = await buildContext(tester);
    expect(context.colorTertiaryText, Colors.white30);
  });

  testWidgets("colorTertiaryText is black38 in light mode", (tester) async {
    AdairFlutterLibAppConfig.get.init(
      appName: "Test App",
      themeMode: () => ThemeMode.light,
    );
    var context = await buildContext(tester);
    expect(context.colorTertiaryText, Colors.black38);
  });

  testWidgets("colorCard uses cardTheme.color when set", (tester) async {
    AdairFlutterLibAppConfig.get.init(appName: "Test App");
    var context = await pumpContext(
      tester,
      (_) => const SizedBox(),
      theme: ThemeData(cardTheme: const CardThemeData(color: Colors.teal)),
    );
    expect(context.colorCard, Colors.teal);
  });

  testWidgets(
    "colorCard falls back to colorScheme.surface when cardTheme.color is unset",
    (tester) async {
      AdairFlutterLibAppConfig.get.init(appName: "Test App");
      var context = await pumpContext(
        tester,
        (_) => const SizedBox(),
        theme: ThemeData(
          colorScheme: const ColorScheme.light(surface: Colors.orange),
        ),
      );
      expect(context.colorCard, Colors.orange);
    },
  );

  testWidgets("stylePrimary has the same weight in Material 2 and 3", (
    tester,
  ) async {
    for (final useMaterial3 in [false, true]) {
      final context = await pumpContext(
        tester,
        (_) => const SizedBox(),
        useMaterial3: useMaterial3,
      );
      expect(context.stylePrimary.fontSize, 16);
      expect(context.stylePrimary.fontWeight, FontWeight.normal);
    }
  });

  testWidgets("stylePrimary uses the theme's font size", (tester) async {
    final context = await pumpContext(
      tester,
      (_) => const SizedBox(),
      theme: ThemeData(
        textTheme: const TextTheme(titleMedium: TextStyle(fontSize: 21)),
      ),
    );
    expect(context.stylePrimary.fontSize, 21);
    expect(context.styleError.fontSize, 21);
  });

  testWidgets("styleError uses the theme's error color", (tester) async {
    final context = await pumpContext(
      tester,
      (_) => const SizedBox(),
      theme: ThemeData(
        colorScheme: const ColorScheme.light(error: Colors.purple),
      ),
    );
    expect(context.styleError.color, Colors.purple);
  });

  testWidgets("Error color is the same in light and dark themes", (
    tester,
  ) async {
    AdairFlutterLibAppConfig.get.init(appName: "Test App");
    expect(AdairFlutterLibTheme.light().colorScheme.error, Colors.red);
    expect(AdairFlutterLibTheme.dark().colorScheme.error, Colors.red);
  });

  testWidgets("styleDisabled uses the theme's disabled color", (tester) async {
    final context = await pumpContext(
      tester,
      (_) => const SizedBox(),
      theme: ThemeData(disabledColor: Colors.teal),
    );
    expect(context.styleDisabled.color, Colors.teal);
  });

  testWidgets("styleTitle1 is the same size in light and dark themes", (
    tester,
  ) async {
    AdairFlutterLibAppConfig.get.init(appName: "Test App");
    for (final theme in [
      AdairFlutterLibTheme.light(),
      AdairFlutterLibTheme.dark(),
    ]) {
      final context = await pumpContext(
        tester,
        (_) => const SizedBox(),
        theme: theme,
      );
      await tester.pumpAndSettle();
      expect(context.styleTitle1.fontSize, 36);
    }
  });
}

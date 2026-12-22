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
      appName: () => "Test App",
      themeMode: () => ThemeMode.dark,
    );
    var context = await buildContext(tester);
    expect(context.colorTertiaryText, Colors.white30);
  });

  testWidgets("colorTertiaryText is black38 in light mode", (tester) async {
    AdairFlutterLibAppConfig.get.init(
      appName: () => "Test App",
      themeMode: () => ThemeMode.light,
    );
    var context = await buildContext(tester);
    expect(context.colorTertiaryText, Colors.black38);
  });

  testWidgets("colorCard uses cardTheme.color when set", (tester) async {
    AdairFlutterLibAppConfig.get.init(appName: () => "Test App");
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
      AdairFlutterLibAppConfig.get.init(appName: () => "Test App");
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
}
